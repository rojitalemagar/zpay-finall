enum TransactionType { topup, transferIn, transferOut, billPayment }

TransactionType transactionTypeFromApi(String value) {
  switch (value) {
    case 'TOPUP':
      return TransactionType.topup;
    case 'TRANSFER_IN':
      return TransactionType.transferIn;
    case 'TRANSFER_OUT':
      return TransactionType.transferOut;
    case 'BILL_PAYMENT':
      return TransactionType.billPayment;
  }
  throw ArgumentError('Unknown transaction type: $value');
}

String transactionTypeToApi(TransactionType type) {
  switch (type) {
    case TransactionType.topup:
      return 'TOPUP';
    case TransactionType.transferIn:
      return 'TRANSFER_IN';
    case TransactionType.transferOut:
      return 'TRANSFER_OUT';
    case TransactionType.billPayment:
      return 'BILL_PAYMENT';
  }
}

class WalletTransaction {
  const WalletTransaction({
    required this.id,
    required this.type,
    required this.amountNpr,
    required this.counterpart,
    required this.reference,
    required this.note,
    required this.createdAt,
  });

  factory WalletTransaction.fromJson(Map<String, dynamic> json) {
    return WalletTransaction(
      id: json['id'] as String,
      type: transactionTypeFromApi(json['type'] as String),
      amountNpr: json['amountNpr'] as int,
      counterpart: json['counterpart'] as String,
      reference: json['reference'] as String,
      note: json['note'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String).toLocal(),
    );
  }

  final String id;
  final TransactionType type;
  final int amountNpr;
  final String counterpart;
  final String reference;
  final String? note;
  final DateTime createdAt;

  bool get isCredit => type == TransactionType.topup || type == TransactionType.transferIn;
}
