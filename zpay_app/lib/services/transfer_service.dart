import '../core/api_client.dart';
import '../models/wallet_summary.dart';
import '../models/wallet_transaction.dart';

abstract class TransferService {
  Future<RecipientPreview> lookupRecipient(String phone);

  Future<WalletTransaction> sendMoney({
    required String recipientPhone,
    required int amountNpr,
    String? note,
    required String pin,
  });
}

class HttpTransferService implements TransferService {
  HttpTransferService(this._client);

  final ApiClient _client;

  @override
  Future<RecipientPreview> lookupRecipient(String phone) async {
    final json = await _client.get('/users/lookup', query: {'phone': phone});
    return RecipientPreview.fromJson(json as Map<String, dynamic>);
  }

  @override
  Future<WalletTransaction> sendMoney({
    required String recipientPhone,
    required int amountNpr,
    String? note,
    required String pin,
  }) async {
    final json = await _client.post(
      '/transfers',
      body: {
        'recipientPhone': recipientPhone,
        'amountNpr': amountNpr,
        if (note != null && note.trim().isNotEmpty) 'note': note.trim(),
        'pin': pin,
      },
    ) as Map<String, dynamic>;
    return WalletTransaction.fromJson(json['transaction'] as Map<String, dynamic>);
  }
}
