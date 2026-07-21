import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/api_exception.dart';
import '../models/biller.dart';
import '../services/bills_service.dart';
import '../widgets/async_state.dart';
import '../widgets/layout.dart';
import '../widgets/tiles.dart';
import 'bill_lookup_screen.dart';

class PayBillsScreen extends StatefulWidget {
  const PayBillsScreen({super.key});

  @override
  State<PayBillsScreen> createState() => _PayBillsScreenState();
}

class _PayBillsScreenState extends State<PayBillsScreen> {
  late final BillsService _billsService = context.read<BillsService>();
  List<Biller>? _billers;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final billers = await _billsService.listBillers();
      if (mounted) setState(() => _billers = billers);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ZPayScrollPage(
      title: 'Pay Bills',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Select Bill Type', style: TextStyle(color: Color(0xFF16213E), fontWeight: FontWeight.w900)),
          const SizedBox(height: 12),
          if (_error != null)
            InlineErrorView(message: _error!, onRetry: _load)
          else if (_billers == null)
            const LoadingView()
          else
            for (final biller in _billers!) ...[
              ListActionTile(
                icon: biller.iconData,
                title: biller.name,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => BillLookupScreen(biller: biller, billsService: _billsService)),
                ),
              ),
              const SizedBox(height: 10),
            ],
        ],
      ),
    );
  }
}
