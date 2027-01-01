import 'package:intl/intl.dart';

class AppDates {
  AppDates._();

  static final _api = DateFormat('yyyy-MM-dd');
  static final _long = DateFormat('EEEE, d MMM yyyy');
  static final _short = DateFormat('d MMM yyyy');
  static final _day = DateFormat('EEE, d MMM yyyy');

  static String toApi(DateTime date) => _api.format(date);

  static DateTime? fromApi(String? value) =>
      value == null ? null : DateTime.tryParse(value);

  static String long(DateTime date) => _long.format(date);

  static String short(DateTime date) => _short.format(date);

  static String dayFromApi(String? value) {
    final date = fromApi(value);
    return date == null ? '' : _day.format(date);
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
    if (days <= 0) return 'Today';
    if (days == 1) return 'Yesterday';
    if (days < 7) return '$days days ago';
    return short(date);
  }
}
