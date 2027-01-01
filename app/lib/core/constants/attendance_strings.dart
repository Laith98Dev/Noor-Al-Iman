class AttendanceStrings {
  AttendanceStrings._();

  static const title = 'Attendance';
  static const today = 'Today';
  static const marked = 'marked';
  static const markAllPresent = 'Mark all present';
  static const addNote = 'Add note';
  static const editNote = 'Edit note';
  static const note = 'Note';
  static const saveNote = 'Save note';
  static const attendanceSaved = 'Attendance saved';
  static const saveAttendance = 'Save Attendance';
  static const updateAttendance = 'Update Attendance';
  static const alreadySaved =
      'Attendance for this day was saved. You can still make changes.';
  static const present = 'Present';
  static const absent = 'Absent';
  static const late = 'Late';
  static const noteTooLong = 'Use 100 characters or fewer';
  static const presentShort = 'P';
  static const absentShort = 'A';
  static const lateShort = 'L';

  static String appBarTitle(String classroomName) => '$title · $classroomName';
  static String progress(int count, int total) => '$count of $total marked';
  static String saveButton(bool updating, int marked, int total) =>
      '${updating ? updateAttendance : saveAttendance} ($marked/$total)';
}
