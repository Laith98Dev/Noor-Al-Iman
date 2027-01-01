import 'package:flutter/foundation.dart';

import '../core/l10n/l10n.dart';
import '../core/storage/token_storage.dart';

/// The app language. Arabic unless the user picked English.
class LanguageProvider extends ChangeNotifier {
  LanguageProvider(this._storage);

  final TokenStorage _storage;

  AppLanguage get language => L10n.current;
  bool get isArabic => L10n.isArabic;

  /// Reads the saved choice. Call before the first frame to avoid a flash.
  Future<void> load() async {
    L10n.use(AppLanguage.fromCode(await _storage.readLanguage()));
    notifyListeners();
  }

  Future<void> set(AppLanguage value) async {
    if (value == L10n.current) return;
    L10n.use(value);
    notifyListeners();
    await _storage.saveLanguage(value.name);
  }
}
