import '../l10n/l10n.dart';

class AttendanceStrings {
  AttendanceStrings._();

  static String get title => tr('Attendance', 'الحضور');
  static String get unsavedTitle =>
      tr('Leave without saving?', 'المغادرة دون حفظ؟');
  static String get unsavedMessage => tr(
    'The attendance you marked has not been saved yet.',
    'لم يتم حفظ الحضور الذي سجّلته بعد.',
  );
  static String get leave => tr('Leave', 'مغادرة');
  static String get today => tr('Today', 'اليوم');
  static String get marked => tr('marked', 'مسجّل');
  static String get markAllPresent =>
      tr('Mark all present', 'تسجيل الجميع حاضرين');
  static String get addNote => tr('Add note', 'إضافة ملاحظة');
  static String get editNote => tr('Edit note', 'تعديل الملاحظة');
  static String get note => tr('Note', 'ملاحظة');
  static String get saveNote => tr('Save note', 'حفظ الملاحظة');
  static String get attendanceSaved => tr('Attendance saved', 'تم حفظ الحضور');
  static String get saveAttendance => tr('Save Attendance', 'حفظ الحضور');
  static String get updateAttendance => tr('Update Attendance', 'تحديث الحضور');
  static String get alreadySaved => tr(
    'Attendance for this day was saved. You can still make changes.',
    'تم حفظ حضور هذا اليوم، ويمكنك إجراء تعديلات.',
  );
  static String get present => tr('Present', 'حاضر');
  static String get absent => tr('Absent', 'غائب');
  static String get late => tr('Late', 'متأخر');
  static String get noteTooLong =>
      tr('Use 100 characters or fewer', 'استخدم 100 حرف أو أقل');
  static String get presentShort => tr('P', 'ح');
  static String get absentShort => tr('A', 'غ');
  static String get lateShort => tr('L', 'ت');

  static String appBarTitle(String classroomName) => '$title · $classroomName';
  static String progress(int count, int total) =>
      tr('$count of $total marked', 'تم تسجيل $count من $total');
  static String saveButton(bool updating, int marked, int total) =>
      '${updating ? updateAttendance : saveAttendance} ($marked/$total)';
}
