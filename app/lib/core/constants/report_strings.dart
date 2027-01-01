class ReportStrings {
  ReportStrings._();

  static const title = 'Reports';
  static const thisMonth = 'This month';
  static const lastMonth = 'Last month';
  static const allTime = 'All time';
  static const attendanceSummary = 'Attendance summary';
  static const seeAll = 'See all';
  static const showLess = 'Show less';
  static const present = 'Present';
  static const late = 'Late';
  static const absent = 'Absent';
  static String absentCount(int n) => '$n absent';
  static const mostAbsences = 'most absences first';
  static const noAttendance = 'No attendance records for this period.';
  static const studentsWithoutGifts = 'Students with no gifts';
  static const tapToSee = 'Tap to see the list';
  static const everyoneHasGift = 'Every active student has received a gift.';
  static const classesAboveAverage = 'Classes above average size';
  static String averageLine(double average, List<String> names) {
    final avg = average.toStringAsFixed(1);
    return names.isEmpty
        ? 'Average is $avg students'
        : 'Average is $avg students · ${names.join(', ')}';
  }

  static String memorizationTitle(String period) => 'Memorization $period';
  static const recordsAdded = 'records added in this period';
}
