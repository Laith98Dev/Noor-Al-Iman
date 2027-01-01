import '../l10n/l10n.dart';

class ReportStrings {
  ReportStrings._();

  static String get title => tr('Reports', 'التقارير');
  static String get thisMonth => tr('This month', 'هذا الشهر');
  static String get lastMonth => tr('Last month', 'الشهر الماضي');
  static String get allTime => tr('All time', 'كل الفترات');
  static String get attendanceSummary =>
      tr('Attendance summary', 'ملخص الحضور');
  static String get seeAll => tr('See all', 'عرض الكل');
  static String get showLess => tr('Show less', 'عرض أقل');
  static String get present => tr('Present', 'حاضر');
  static String get late => tr('Late', 'متأخر');
  static String get absent => tr('Absent', 'غائب');
  static String absentCount(int n) => tr('$n absent', 'غياب $n');
  static String get mostAbsences =>
      tr('most absences first', 'الأكثر غيابًا أولًا');
  static String get noAttendance => tr(
    'No attendance records for this period.',
    'لا توجد سجلات حضور في هذه الفترة.',
  );
  static String get studentsWithoutGifts =>
      tr('Students with no gifts', 'طلاب لم يحصلوا على هدايا');
  static String get tapToSee => tr('Tap to see the list', 'اضغط لعرض القائمة');
  static String get everyoneHasGift => tr(
    'Every active student has received a gift.',
    'حصل كل الطلاب النشطين على هدية.',
  );
  static String get classesAboveAverage =>
      tr('Classes above average size', 'صفوف أكبر من المتوسط');
  static String averageLine(double average, List<String> names) {
    final avg = average.toStringAsFixed(1);
    final base = tr('Average is $avg students', 'المتوسط $avg طالب');
    return names.isEmpty ? base : '$base · ${names.join('، ')}';
  }

  static String memorizationTitle(String period) =>
      tr('Memorization $period', 'الحفظ · $period');
  static String get recordsAdded =>
      tr('records added in this period', 'سجلات أُضيفت في هذه الفترة');
}
