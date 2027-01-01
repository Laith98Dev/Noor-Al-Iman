import '../constants/surahs.dart';
import 'l10n.dart';

/// Values the API stores in English, shown in the current language.
class DataLabels {
  DataLabels._();

  static String status(String value) => switch (value) {
    'Present' => tr('Present', 'حاضر'),
    'Absent' => tr('Absent', 'غائب'),
    'Late' => tr('Late', 'متأخر'),
    _ => value,
  };

  static String evaluation(String value) => switch (value) {
    'Weak' => tr('Weak', 'ضعيف'),
    'Good' => tr('Good', 'جيد'),
    'Very good' => tr('Very good', 'جيد جدًا'),
    'Excellent' => tr('Excellent', 'ممتاز'),
    _ => value,
  };

  static const _gifts = {
    'Book': 'كتاب',
    'Certificate': 'شهادة',
    'Mushaf': 'مصحف',
    'Prayer mat': 'سجادة صلاة',
    'Voucher': 'قسيمة',
  };

  /// Known gift types are translated; new ones keep the name the admin typed.
  static String gift(String name) =>
      L10n.isArabic ? (_gifts[name] ?? name) : name;

  static const _curricula = {
    'Juz Amma': 'جزء عمّ',
    'Juz Tabarak': 'جزء تبارك',
    'Surah Al-Baqarah': 'سورة البقرة',
  };

  static String curriculum(String name) =>
      L10n.isArabic ? (_curricula[name] ?? name) : name;

  /// A Surah's name from its English name as stored by the API.
  static String surah(String englishName) {
    if (!L10n.isArabic) return englishName;
    for (final s in surahs) {
      if (s.name == englishName) return s.arabicName;
    }
    return englishName;
  }
}
