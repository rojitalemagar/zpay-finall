class ZPayUser {
  const ZPayUser({
    required this.id,
    required this.fullName,
    required this.phone,
    required this.email,
    required this.phoneVerified,
    required this.hasPin,
  });

  factory ZPayUser.fromJson(Map<String, dynamic> json) {
    return ZPayUser(
      id: json['id'] as String,
      fullName: json['fullName'] as String,
      phone: json['phone'] as String,
      email: json['email'] as String,
      phoneVerified: json['phoneVerified'] as bool,
      hasPin: json['hasPin'] as bool,
    );
  }

  final String id;
  final String fullName;
  final String phone;
  final String email;
  final bool phoneVerified;
  final bool hasPin;

  ZPayUser copyWith({bool? phoneVerified, bool? hasPin, String? fullName}) {
    return ZPayUser(
      id: id,
      fullName: fullName ?? this.fullName,
      phone: phone,
      email: email,
      phoneVerified: phoneVerified ?? this.phoneVerified,
      hasPin: hasPin ?? this.hasPin,
    );
  }
}
