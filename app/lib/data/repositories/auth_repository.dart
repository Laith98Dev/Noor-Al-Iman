import '../../core/network/api_client.dart';
import '../../core/storage/token_storage.dart';
import '../models/app_user.dart';

class AuthRepository {
  AuthRepository(this._api, this._storage);

  final ApiClient _api;
  final TokenStorage _storage;

  Future<AppUser> login(String email, String password, UserRole role) async {
    final data = await _api.post(
      '/auth/login',
      body: {'email': email, 'password': password, 'role': role.name},
    );
    await _storage.saveToken(data['token'] as String);
    return AppUser.fromJson(data['user'] as Map<String, dynamic>);
  }

  Future<AppUser?> restore() async {
    if (await _storage.readToken() == null) return null;
    final data = await _api.get('/auth/me');
    return AppUser.fromJson(data as Map<String, dynamic>);
  }

  Future<void> changePassword(String oldPassword, String newPassword) =>
      _api.post(
        '/auth/change-password',
        body: {'old_password': oldPassword, 'new_password': newPassword},
      );

  Future<void> logout() => _storage.clearToken();
}
