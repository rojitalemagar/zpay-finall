import '../core/api_client.dart';
import '../models/biller.dart';
import '../models/wallet_transaction.dart';

abstract class BillsService {
  Future<List<Biller>> listBillers();

  Future<BillDue> lookupDue({required String billerId, required String customerId});

  Future<WalletTransaction> payBill({
    required String billerId,
    required String customerId,
    required int amountNpr,
    required String pin,
  });
}

class HttpBillsService implements BillsService {
  HttpBillsService(this._client);

  final ApiClient _client;

  @override
  Future<List<Biller>> listBillers() async {
    final json = await _client.get('/bills') as Map<String, dynamic>;
    return (json['billers'] as List).map((e) => Biller.fromJson(e as Map<String, dynamic>)).toList();
  }

  @override
  Future<BillDue> lookupDue({required String billerId, required String customerId}) async {
    final json = await _client.post(
      '/bills/lookup',
      body: {'billerId': billerId, 'customerId': customerId},
    );
    return BillDue.fromJson(json as Map<String, dynamic>);
  }

  @override
  Future<WalletTransaction> payBill({
    required String billerId,
    required String customerId,
    required int amountNpr,
    required String pin,
  }) async {
    final json = await _client.post(
      '/bills/pay',
      body: {'billerId': billerId, 'customerId': customerId, 'amountNpr': amountNpr, 'pin': pin},
    ) as Map<String, dynamic>;
    return WalletTransaction.fromJson(json['transaction'] as Map<String, dynamic>);
  }
}
