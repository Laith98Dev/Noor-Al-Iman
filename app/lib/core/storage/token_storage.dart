import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class TokenStorage {
  TokenStorage([FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage();

  static const _tokenKey = 'auth_token';
  static const _themeKey = 'theme_mode';
  static const _languageKey = 'language';

  final FlutterSecureStorage _storage;
  String? _cached;

  Future<String?> readToken() async =>
      _cached ??= await _storage.read(key: _tokenKey);

  Future<void> saveToken(String token) async {
    _cached = token;
    await _storage.write(key: _tokenKey, value: token);
  }

  Future<void> clearToken() async {
    _cached = null;
    await _storage.delete(key: _tokenKey);
  }

  Future<String?> readThemeMode() => _storage.read(key: _themeKey);

  Future<void> saveThemeMode(String mode) =>
      _storage.write(key: _themeKey, value: mode);

  Future<String?> readLanguage() => _storage.read(key: _languageKey);

  Future<void> saveLanguage(String code) =>
      _storage.write(key: _languageKey, value: code);
}
