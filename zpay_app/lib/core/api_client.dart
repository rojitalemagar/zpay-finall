import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_exception.dart';
import 'app_config.dart';

/// Thin JSON REST client shared by every service. It knows how to attach the
/// current access token and, on a 401, ask [refreshAccessToken] for a new one
/// and retry the request exactly once before giving up and calling
/// [onSessionExpired] so the app can drop back to the login screen.
class ApiClient {
  ApiClient({String? baseUrl, http.Client? httpClient})
    : baseUrl = baseUrl ?? AppConfig.apiBaseUrl,
      _client = httpClient ?? http.Client();

  final String baseUrl;
  final http.Client _client;

  String? accessToken;
  Future<bool> Function()? refreshAccessToken;
  void Function()? onSessionExpired;

  Future<dynamic> get(String path, {Map<String, String>? query, bool auth = true}) {
    return _send('GET', path, query: query, auth: auth);
  }

  Future<dynamic> post(String path, {Object? body, bool auth = true}) {
    return _send('POST', path, body: body, auth: auth);
  }

  Future<dynamic> patch(String path, {Object? body, bool auth = true}) {
    return _send('PATCH', path, body: body, auth: auth);
  }

  Future<dynamic> _send(
    String method,
    String path, {
    Map<String, String>? query,
    Object? body,
    bool auth = true,
    bool isRetry = false,
  }) async {
    final uri = Uri.parse('$baseUrl$path').replace(queryParameters: query);
    final headers = <String, String>{'Content-Type': 'application/json'};
    if (auth && accessToken != null) {
      headers['Authorization'] = 'Bearer $accessToken';
    }

    http.Response response;
    try {
      response = await _client
          .send(
            http.Request(method, uri)
              ..headers.addAll(headers)
              ..body = body == null ? '' : jsonEncode(body),
          )
          .then(http.Response.fromStream);
    } catch (_) {
      throw const ApiException(
        statusCode: 0,
        message: 'Could not reach the server. Check your connection and try again.',
      );
    }

    final decoded = response.body.isEmpty ? null : jsonDecode(response.body);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return decoded;
    }

    if (response.statusCode == 401 && auth && !isRetry && refreshAccessToken != null) {
      final refreshed = await refreshAccessToken!();
      if (refreshed) {
        return _send(method, path, query: query, body: body, auth: auth, isRetry: true);
      }
      onSessionExpired?.call();
    }

    final errorMap = (decoded is Map && decoded['error'] is Map) ? decoded['error'] as Map : const {};
    throw ApiException(
      statusCode: response.statusCode,
      message: (errorMap['message'] as String?) ?? 'Something went wrong. Please try again.',
      code: errorMap['code'] as String?,
    );
  }
}
