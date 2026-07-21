/// Thrown by [ApiClient] for any non-2xx response, and by services for local
/// validation issues, so screens can always show a friendly message.
class ApiException implements Exception {
  const ApiException({required this.statusCode, required this.message, this.code});

  final int statusCode;
  final String message;
  final String? code;

  bool get isUnauthorized => statusCode == 401;

  @override
  String toString() => message;
}
