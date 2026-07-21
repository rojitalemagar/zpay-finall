import 'package:flutter/foundation.dart';
import '../core/api_exception.dart';
import '../models/wallet_summary.dart';
import '../models/wallet_transaction.dart';
import '../services/wallet_service.dart';

/// Home-dashboard-facing wallet state: balance, this-month spending, and a short
/// list of recent transactions. Screens that make a payment call [refresh] again
/// afterwards so the dashboard reflects the new balance immediately.
class WalletProvider extends ChangeNotifier {
  WalletProvider({required WalletService walletService}) : _walletService = walletService;

  final WalletService _walletService;

  WalletSummary? _summary;
  List<WalletTransaction> _recentTransactions = const [];
  bool _isLoading = false;
  String? _error;

  WalletSummary? get summary => _summary;
  List<WalletTransaction> get recentTransactions => _recentTransactions;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> refresh() async {
    _isLoading = true;
    notifyListeners();
    try {
      final results = await Future.wait([
        _walletService.getSummary(),
        _walletService.listTransactions(limit: 5),
      ]);
      _summary = results[0] as WalletSummary;
      _recentTransactions = (results[1] as TransactionPage).items;
      _error = null;
    } on ApiException catch (e) {
      _error = e.message;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
