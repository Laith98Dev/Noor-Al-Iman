import '../l10n/l10n.dart';

class DashboardStrings {
  DashboardStrings._();

  static String get greeting => tr('Assalamu alaikum,', 'السلام عليكم،');
  static String get students => tr('Students', 'الطلاب');
  static String get classrooms => tr('Classrooms', 'الصفوف');
  static String get attendance => tr('Attendance', 'الحضور');
  static String get curricula => tr('Curricula', 'المناهج');
  static String get giftCatalog => tr('Gift Catalog', 'قائمة الهدايا');
  static String get reports => tr('Reports', 'التقارير');
  static String get teachersSupervisors =>
      tr('Teachers & Supervisors', 'المعلمون والمشرفون');
  static String get myClassroom => tr('My Classroom', 'صفّي');
  static String get takeAttendance => tr('Take attendance', 'تسجيل الحضور');
  static String get editAttendance =>
      tr("Edit today's attendance", 'تعديل حضور اليوم');
  static String get attendanceDone => tr('Attendance done', 'تم تسجيل الحضور');
  static String get myStudents => tr('My students', 'طلابي');
  static String get supervision => tr('Supervision', 'الإشراف');
  static String get needsAttention => tr('Needs attention', 'بحاجة إلى متابعة');
  static String get absencesThisMonth =>
      tr('absences this month', 'غياب هذا الشهر');

  static String registered(int n) => tr('$n registered', '$n مسجّل');
  static String active(int n) => tr('$n active', '$n نشط');
  static String get curriculaHint =>
      tr('Programs of study', 'البرامج الدراسية');
  static String get giftsHint => tr('Rewards for students', 'مكافآت الطلاب');
  static String get reportsHint => tr('This month', 'هذا الشهر');

  static String get noClassrooms =>
      tr('No classrooms are assigned to you yet.', 'لم يُسند إليك أي صف بعد.');
  static String classTitle(String name, String curriculum) =>
      tr('Class $name · $curriculum', 'صف $name · $curriculum');
  static String classInfo(int students, String supervisor) => tr(
    '${studentsCount(students)} · Supervisor: $supervisor',
    '${studentsCount(students)} · المشرف: $supervisor',
  );
  static String get addProgress => tr('Add Progress', 'إضافة حفظ');
  static String get seeAll => tr('See all', 'عرض الكل');
  static String get attendanceDoneMessage => tr(
    "Today's attendance is saved. You can still edit it.",
    'تم حفظ حضور اليوم، ويمكنك تعديله.',
  );
  static String lastSurah(String name) =>
      tr('Last: Surah $name', 'آخر حفظ: سورة $name');
  static String get noProgressYet => tr('No progress yet', 'لا يوجد حفظ بعد');
  static String get myClassrooms => tr('My classrooms', 'صفوفي');
  static String get attendanceThisWeek =>
      tr('Attendance this week', 'الحضور هذا الأسبوع');
  static String get needsAttentionCaps =>
      tr('NEEDS ATTENTION', 'بحاجة إلى متابعة');
  static String absentStudents(int n) => L10n.isArabic
      ? '${studentsCount(n)} غابوا 3 مرات أو أكثر هذا الشهر'
      : (n == 1
            ? '1 student absent 3+ times this month'
            : '$n students absent 3+ times this month');
  static String get tapToSee => tr('Tap to see the list', 'اضغط لعرض القائمة');
  static String studentsCount(int n) => trCount(
    n,
    en1: '1 student',
    enMany: 'students',
    ar1: 'طالب واحد',
    ar2: 'طالبان',
    ar3to10: 'طلاب',
    arMany: 'طالبًا',
  );
  static String teacherAndCurriculum(String teacher, String curriculum) =>
      tr('Teacher: $teacher · $curriculum', 'المعلم: $teacher · $curriculum');
  static String absences(int n) => trCount(
    n,
    en1: '1 absence',
    enMany: 'absences',
    ar1: 'غياب واحد',
    ar2: 'غيابان',
    ar3to10: 'مرات غياب',
    arMany: 'مرة غياب',
  );
  static String get lastSevenDays => tr('Last 7 days', 'آخر 7 أيام');
  static String className(String name) => tr('Class $name', 'صف $name');
}
