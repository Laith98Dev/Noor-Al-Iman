class DashboardStrings {
  DashboardStrings._();

  static const greeting = 'Assalamu alaikum,';
  static const students = 'Students';
  static const classrooms = 'Classrooms';
  static const attendance = 'Attendance';
  static const curricula = 'Curricula';
  static const giftCatalog = 'Gift Catalog';
  static const reports = 'Reports';
  static const teachersSupervisors = 'Teachers & Supervisors';
  static const myClassroom = 'My Classroom';
  static const takeAttendance = 'Take attendance';
  static const editAttendance = "Edit today's attendance";
  static const attendanceDone = 'Attendance done';
  static const myStudents = 'My students';
  static const supervision = 'Supervision';
  static const needsAttention = 'Needs attention';
  static const absencesThisMonth = 'absences this month';

  static String registered(int n) => '$n registered';
  static String active(int n) => '$n active';
  static const curriculaHint = 'Programs of study';
  static const giftsHint = 'Rewards for students';
  static const reportsHint = 'This month';

  static const noClassrooms = 'No classrooms are assigned to you yet.';
  static String classTitle(String name, String curriculum) =>
      'Class $name · $curriculum';
  static String classInfo(int students, String supervisor) =>
      '${students == 1 ? '1 student' : '$students students'} · Supervisor: $supervisor';
  static const addProgress = 'Add Progress';
  static const seeAll = 'See all';
  static const attendanceDoneMessage =
      "Today's attendance is saved. You can still edit it.";
  static String lastSurah(String name) => 'Last: Surah $name';
  static const noProgressYet = 'No progress yet';
  static const myClassrooms = 'My classrooms';
  static const attendanceThisWeek = 'Attendance this week';
  static const needsAttentionCaps = 'NEEDS ATTENTION';
  static String absentStudents(int n) => n == 1
      ? '1 student absent 3+ times this month'
      : '$n students absent 3+ times this month';
  static const tapToSee = 'Tap to see the list';
  static String studentsCount(int n) => n == 1 ? '1 student' : '$n students';
  static String teacherAndCurriculum(String teacher, String curriculum) =>
      'Teacher: $teacher · $curriculum';
  static String absences(int n) => n == 1 ? '1 absence' : '$n absences';
  static const lastSevenDays = 'Last 7 days';
  static String className(String name) => 'Class $name';
}
