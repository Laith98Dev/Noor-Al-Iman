import '../l10n/l10n.dart';

class ClassroomStrings {
  ClassroomStrings._();

  static String get classrooms => tr('Classrooms', 'الصفوف');
  static String get classroom => tr('Classroom', 'الصف');
  static String get newClassroom => tr('New Classroom', 'صف جديد');
  static String get editClassroom => tr('Edit Classroom', 'تعديل الصف');
  static String get classroomName => tr('Classroom name *', 'اسم الصف *');
  static String get maxSize => tr('Max size *', 'السعة القصوى *');
  static String get teacher => tr('Teacher *', 'المعلم *');
  static String get supervisor => tr('Supervisor *', 'المشرف *');
  static String get curriculum => tr('Curriculum *', 'المنهج *');
  static String get enrolledStudents =>
      tr('Enrolled students', 'الطلاب المسجّلون');
  static String get enrollStudents => tr('Enroll students', 'تسجيل طلاب');
  static String get enroll => tr('Enroll', 'تسجيل');
  static String get classroomFull => tr('Classroom is full', 'الصف ممتلئ');
  static String get full => tr('Full', 'ممتلئ');
  static String get noClassrooms => tr('No classrooms yet', 'لا توجد صفوف بعد');
  static String get noStudents =>
      tr('No students enrolled', 'لا يوجد طلاب مسجّلون');
  static String get noCurricula => tr('No curricula yet', 'لا توجد مناهج بعد');
  static String get addCurriculum => tr('Add curriculum', 'إضافة منهج');
  static String get curriculumName => tr('Curriculum name *', 'اسم المنهج *');
  static String get createClassroom => tr('Create Classroom', 'إنشاء الصف');
  static String get updateClassroom => tr('Save classroom', 'حفظ الصف');
  static String get editClassroomAction => tr('Edit Classroom', 'تعديل الصف');
  static String get removeStudent => tr('Remove student', 'إزالة الطالب');
  static String get removeStudentMessage => tr(
    'Remove this student from the classroom?',
    'هل تريد إزالة هذا الطالب من الصف؟',
  );
  static String get saved => tr('Classroom saved', 'تم حفظ الصف');
  static String get studentRemoved => tr('Student removed', 'تمت إزالة الطالب');
  static String get studentsEnrolled =>
      tr('Students enrolled', 'تم تسجيل الطلاب');
  static String get curriculumAdded =>
      tr('Curriculum added', 'تمت إضافة المنهج');
  static String get duplicate => tr(
    'A classroom or curriculum with this name already exists.',
    'يوجد صف أو منهج بهذا الاسم.',
  );
  static String get maxBelowEnrolled => tr(
    'Max size cannot be lower than enrolled students.',
    'لا يمكن أن تكون السعة أقل من عدد الطلاب المسجّلين.',
  );
  static String get selectRequired =>
      tr('Please make a selection', 'يرجى الاختيار');
  static String get unassignedStudents =>
      tr('Unassigned students', 'طلاب بلا صف');
  static String get seatsLeft => tr('seats left', 'مقاعد متبقية');
  static String get searchUnassigned =>
      tr('Search unassigned students', 'ابحث في الطلاب بلا صف');
  static String title(String name) => tr('Class $name', 'صف $name');
  static String teacherLine(String name) =>
      tr('Teacher: $name', 'المعلم: $name');
  static String supervisorLine(String name) =>
      tr('Supervisor: $name', 'المشرف: $name');
  static String get teacherLabel => tr('Teacher', 'المعلم');
  static String get supervisorLabel => tr('Supervisor', 'المشرف');
  static String get curriculumLabel => tr('Curriculum', 'المنهج');
  static String get capacity => tr('Capacity', 'السعة');
  static String fullBadge(int enrolled, int max) =>
      '$enrolled/$max · ${tr('Full', 'ممتلئ')}';
  static String get showAll => tr('Show all students', 'عرض جميع الطلاب');
  static String get noUnassigned => tr(
    'Every active student already has a classroom.',
    'كل الطلاب النشطين مسجّلون في صفوف.',
  );
  static String enrollCount(int n) =>
      n == 0 ? enroll : tr('Enroll $n', 'تسجيل $n');
  static String seats(int n) => trCount(
    n,
    en1: '1 seat left',
    enMany: 'seats left',
    ar1: 'مقعد واحد متبقٍ',
    ar2: 'مقعدان متبقيان',
    ar3to10: 'مقاعد متبقية',
    arMany: 'مقعدًا متبقيًا',
  );
  static String get fullMessage => tr(
    'This classroom is full. Raise the max size to enroll more students.',
    'هذا الصف ممتلئ. ارفع السعة القصوى لتسجيل طلاب آخرين.',
  );
  static String get add => tr('Add', 'إضافة');
  static String get curricula => tr('Curricula', 'المناهج');
  static String studentId(int id) => tr('ID $id', 'الرقم $id');
  static String get nameTooLong =>
      tr('At most 20 characters', '20 حرفًا كحد أقصى');
  static String get nameHint => tr('e.g. 5B', 'مثال: 5B');
  static String get nameHelp =>
      tr('Shown to staff, for example Class 5A', 'يظهر للموظفين، مثل صف 5A');
  static String get sizeHelp =>
      tr('Students allowed (1 to 50)', 'عدد الطلاب المسموح (1 إلى 50)');
  static String get decrease => tr('Decrease', 'إنقاص');
  static String get increase => tr('Increase', 'زيادة');
  static String get chooseTeacher => tr('Choose a teacher', 'اختر المعلم');
  static String get chooseSupervisor =>
      tr('Choose a supervisor', 'اختر المشرف');
  static String get chooseCurriculum =>
      tr('Choose a curriculum', 'اختر المنهج');
}
