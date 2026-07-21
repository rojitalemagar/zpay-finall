import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/api_exception.dart';
import '../models/wallet_transaction.dart';
import '../services/wallet_service.dart';
import '../theme.dart';
import '../widgets/async_state.dart';
import '../widgets/cards.dart';
import '../widgets/inputs.dart';
import '../widgets/tiles.dart';

class _FilterOption {
  const _FilterOption(this.label, this.type);

  final String label;
  final TransactionType? type;
}

const _filterOptions = [
  _FilterOption('All', null),
  _FilterOption('Top Up', TransactionType.topup),
  _FilterOption('Received', TransactionType.transferIn),
  _FilterOption('Sent', TransactionType.transferOut),
  _FilterOption('Bill Payment', TransactionType.billPayment),
];

String _dateGroupLabel(DateTime date) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final target = DateTime(date.year, date.month, date.day);
  final difference = today.difference(target).inDays;
  if (difference == 0) return 'Today';
  if (difference == 1) return 'Yesterday';
  return '${date.day} ${_monthName(date.month)} ${date.year}';
}

String _monthName(int month) {
  const names = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  return names[month - 1];
}

class TransactionHistoryScreen extends StatefulWidget {
  const TransactionHistoryScreen({super.key});

  @override
  State<TransactionHistoryScreen> createState() => _TransactionHistoryScreenState();
}

class _TransactionHistoryScreenState extends State<TransactionHistoryScreen> {
  late final WalletService _walletService = context.read<WalletService>();
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();
  Timer? _debounce;

  TransactionType? _filter;
  List<WalletTransaction> _items = [];
  String? _nextCursor;
  bool _isLoading = true;
  bool _isLoadingMore = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
    _scrollController.addListener(_maybeLoadMore);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String _) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), _load);
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final page = await _walletService.listTransactions(
        type: _filter,
        search: _searchController.text.trim().isEmpty ? null : _searchController.text.trim(),
      );
      if (!mounted) return;
      setState(() {
        _items = page.items;
        _nextCursor = page.nextCursor;
      });
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _maybeLoadMore() async {
    if (_isLoadingMore || _nextCursor == null) return;
    if (_scrollController.position.pixels < _scrollController.position.maxScrollExtent - 200) return;

    setState(() => _isLoadingMore = true);
    try {
      final page = await _walletService.listTransactions(
        cursor: _nextCursor,
        type: _filter,
        search: _searchController.text.trim().isEmpty ? null : _searchController.text.trim(),
      );
      if (!mounted) return;
      setState(() {
        _items = [..._items, ...page.items];
        _nextCursor = page.nextCursor;
      });
    } on ApiException catch (_) {
      // A failed "load more" isn't worth blocking the whole screen over; the user can
      // just scroll again to retry.
    } finally {
      if (mounted) setState(() => _isLoadingMore = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Transaction History')),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 0),
              child: Column(
                children: [
                  AppTextField(
                    label: 'Search Transactions',
                    controller: _searchController,
                    prefixIcon: Icons.search_rounded,
                    onChanged: _onSearchChanged,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Text('Filter', style: TextStyle(color: AppColors.muted, fontWeight: FontWeight.w800)),
                      const SizedBox(width: 10),
                      Expanded(
                        child: DropdownButtonFormField<TransactionType?>(
                          initialValue: _filter,
                          decoration: const InputDecoration(contentPadding: EdgeInsets.all(12)),
                          items: _filterOptions
                              .map((option) => DropdownMenuItem(value: option.type, child: Text(option.label)))
                              .toList(),
                          onChanged: (value) {
                            setState(() => _filter = value);
                            _load();
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(child: _buildBody()),
          ],
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_error != null && _items.isEmpty) {
      return SingleChildScrollView(child: InlineErrorView(message: _error!, onRetry: _load));
    }
    if (_isLoading && _items.isEmpty) {
      return const LoadingView();
    }
    if (_items.isEmpty) {
      return const Center(
        child: Text('No transactions found', style: TextStyle(color: AppColors.muted, fontWeight: FontWeight.w600)),
      );
    }

    final groups = <String, List<WalletTransaction>>{};
    for (final transaction in _items) {
      groups.putIfAbsent(_dateGroupLabel(transaction.createdAt), () => []).add(transaction);
    }

    return ListView(
      controller: _scrollController,
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 22),
      children: [
        for (final entry in groups.entries) ...[
          Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: SectionTitle(entry.key)),
          for (var i = 0; i < entry.value.length; i++) ...[
            TransactionTile(transaction: entry.value[i]),
            const SizedBox(height: 10),
          ],
        ],
        if (_isLoadingMore) const LoadingView(),
      ],
    );
  }
}
