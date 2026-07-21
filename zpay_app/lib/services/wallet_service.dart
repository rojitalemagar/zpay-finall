import '../core/api_client.dart';
import '../models/wallet_summary.dart';
import '../models/wallet_transaction.dart';

class TransactionPage {
  const TransactionPage({required this.items, required this.nextCursor});

  final List<WalletTransaction> items;
  final String? nextCursor;
}

abstract class WalletService {
  Future<WalletSummary> getSummary();

  Future<TransactionPage> listTransactions({
    String? cursor,
    int limit = 20,
    TransactionType? type,
    String? search,
  });

  Future<WalletTransaction> topup({required int amountNpr, required String source, required String pin});
}

class HttpWalletService implements WalletService {
  HttpWalletService(this._client);

  final ApiClient _client;

  @override
  Future<WalletSummary> getSummary() async {
    final json = await _client.get('/wallet');
    return WalletSummary.fromJson(json as Map<String, dynamic>);
  }

  @override
  Future<TransactionPage> listTransactions({
    String? cursor,
    int limit = 20,
    TransactionType? type,
    String? search,
  }) async {
    final query = <String, String>{'limit': '$limit'};
    if (cursor != null) query['cursor'] = cursor;
    if (type != null) query['type'] = transactionTypeToApi(type);
    if (search != null && search.trim().isNotEmpty) query['search'] = search.trim();

    final json = await _client.get('/wallet/transactions', query: query) as Map<String, dynamic>;
    return TransactionPage(
      items: (json['items'] as List)
          .map((e) => WalletTransaction.fromJson(e as Map<String, dynamic>))
          .toList(),
      nextCursor: json['nextCursor'] as String?,
    );
  }

  @override
  Future<WalletTransaction> topup({required int amountNpr, required String source, required String pin}) async {
    final json = await _client.post(
      '/wallet/topup',
      body: {'amountNpr': amountNpr, 'source': source, 'pin': pin},
    ) as Map<String, dynamic>;
    return WalletTransaction.fromJson(json['transaction'] as Map<String, dynamic>);
  }
}
