import '../core/api_client.dart';
import '../models/user.dart';

abstract class UserService {
  Future<ZPayUser> getMe();

  Future<ZPayUser> updateMe({String? fullName});
}

class HttpUserService implements UserService {
  HttpUserService(this._client);

  final ApiClient _client;

  @override
  Future<ZPayUser> getMe() async {
    final json = await _client.get('/users/me') as Map<String, dynamic>;
    return ZPayUser.fromJson(json['user'] as Map<String, dynamic>);
  }

  @override
  Future<ZPayUser> updateMe({String? fullName}) async {
    final json = await _client.patch(
      '/users/me',
      body: {'fullName': ?fullName},
    ) as Map<String, dynamic>;
    return ZPayUser.fromJson(json['user'] as Map<String, dynamic>);
  }
}
