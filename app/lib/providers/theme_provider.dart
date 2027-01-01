import 'package:flutter/foundation.dart';

import '../core/storage/token_storage.dart';

class ThemeProvider extends ChangeNotifier {
  ThemeProvider(this._storage);

  final TokenStorage _storage;
  bool isDark = false;

  Future<void> load() async {
    isDark = await _storage.readThemeMode() == 'dark';
    notifyListeners();
  }

  Future<void> setDark(bool value) async {
    isDark = value;
    notifyListeners();
    await _storage.saveThemeMode(value ? 'dark' : 'light');
  }
}
