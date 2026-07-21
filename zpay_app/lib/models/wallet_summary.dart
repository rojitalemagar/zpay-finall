class WalletSummary {
  const WalletSummary({required this.balanceNpr, required this.spendingThisMonthNpr});

  factory WalletSummary.fromJson(Map<String, dynamic> json) {
    return WalletSummary(
      balanceNpr: json['balanceNpr'] as int,
      spendingThisMonthNpr: json['spendingThisMonthNpr'] as int,
    );
  }

  final int balanceNpr;
  final int spendingThisMonthNpr;
}

class RecipientPreview {
  const RecipientPreview({required this.fullName, required this.phone});

  factory RecipientPreview.fromJson(Map<String, dynamic> json) {
    return RecipientPreview(fullName: json['fullName'] as String, phone: json['phone'] as String);
  }

  final String fullName;
  final String phone;
}
