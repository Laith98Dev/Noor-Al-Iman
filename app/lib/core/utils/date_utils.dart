import 'package:intl/intl.dart';

import '../l10n/l10n.dart';

class AppDates {
  AppDates._();

  static final _api = DateFormat('yyyy-MM-dd', 'en');

  // Formats are made per call so they follow the current language.
  static DateFormat get _long => L10n.isArabic
      ? DateFormat('EEEE، d MMMM yyyy', 'ar')
      : DateFormat('EEEE, d MMM yyyy', 'en');
  static DateFormat get _short => L10n.isArabic
      ? DateFormat('d MMMM yyyy', 'ar')
      : DateFormat('d MMM yyyy', 'en');
  static DateFormat get _day => L10n.isArabic
      ? DateFormat('EEEE، d MMMM yyyy', 'ar')
      : DateFormat('EEE, d MMM yyyy', 'en');

  /// Arabic dates use the same 0 to 9 digits as the rest of the app.
  static String _digits(String text) {
    const eastern = '٠١٢٣٤٥٦٧٨٩';
    final out = StringBuffer();
    for (final rune in text.runes) {
      final i = eastern.indexOf(String.fromCharCode(rune));
      out.write(i < 0 ? String.fromCharCode(rune) : '$i');
    }
    return out.toString();
  }

  static String toApi(DateTime date) => _api.format(date);

  static DateTime? fromApi(String? value) =>
      value == null ? null : DateTime.tryParse(value);

  static String long(DateTime date) => _digits(_long.format(date));

  static String short(DateTime date) => _digits(_short.format(date));

  static String dayFromApi(String? value) {
    final date = fromApi(value);
    return date == null ? '' : _digits(_day.format(date));
  }

  static String shortFromApi(String? value) {
    final date = fromApi(value);
    return date == null ? '' : short(date);
  }

  static DateTime today() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  static bool isFuture(DateTime date) => date.isAfter(today());

  /// 'Today', 'Yesterday', 'N days ago' for the last week, then a short date.
  static String relativeFromApi(String? value) {
    final date = fromApi(value);
    if (date == null) return '';
    final days = today()
        .difference(DateTime(date.year, date.month, date.day))
        .inDays;
    if (days <= 0) return tr('Today', 'اليوم');
    if (days == 1) return tr('Yesterday', 'أمس');
    if (days == 2 && L10n.isArabic) return 'قبل يومين';
    if (days < 7) return tr('$days days ago', 'قبل $days أيام');
    return short(date);
  }
}
