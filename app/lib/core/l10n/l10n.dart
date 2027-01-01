import 'package:intl/intl.dart';

enum AppLanguage {
  ar,
  en;

  static AppLanguage fromCode(String? code) =>
      code == 'en' ? AppLanguage.en : AppLanguage.ar;
}

/// The language the app shows. Arabic is the default.
class L10n {
  L10n._();

  static AppLanguage _current = AppLanguage.ar;

  static AppLanguage get current => _current;
  static bool get isArabic => _current == AppLanguage.ar;

  static void use(AppLanguage language) {
    _current = language;
    Intl.defaultLocale = language.name;
  }
}

/// Picks the English or Arabic text for the current language.
String tr(String en, String ar) => L10n.isArabic ? ar : en;

/// Arabic plural for counted words: 1, 2, 3 to 10, then 11 and more.
String trCount(
  int n, {
  required String en1,
  required String enMany,
  required String ar1,
  required String ar2,
  required String ar3to10,
  required String arMany,
}) {
  if (!L10n.isArabic) return n == 1 ? en1 : '$n $enMany';
  if (n == 1) return ar1;
  if (n == 2) return ar2;
  if (n >= 3 && n <= 10) return '$n $ar3to10';
  return '$n $arMany';
}
