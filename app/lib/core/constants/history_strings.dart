import '../l10n/l10n.dart';

class HistoryStrings {
  HistoryStrings._();

  static String get noProgress =>
      tr('No memorization records yet.', 'لا توجد سجلات حفظ بعد.');
  static String get noAttendance =>
      tr('No attendance records yet.', 'لا توجد سجلات حضور بعد.');
  static String surah(String name) => tr('Surah $name', 'سورة $name');
  static String verses(int from, int to) =>
      tr('Verses $from to $to', 'الآيات $from إلى $to');
  static String get present => tr('Present', 'حاضر');
  static String get late => tr('Late', 'متأخر');
  static String get absent => tr('Absent', 'غائب');
}
