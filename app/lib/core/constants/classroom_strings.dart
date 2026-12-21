class ClassroomStrings {
  ClassroomStrings._();

  static const classrooms = 'Classrooms';
  static const classroom = 'Classroom';
  static const newClassroom = 'New Classroom';
  static const editClassroom = 'Edit Classroom';
  static const classroomName = 'Classroom name *';
  static const maxSize = 'Max size *';
  static const teacher = 'Teacher *';
  static const supervisor = 'Supervisor *';
  static const curriculum = 'Curriculum *';
  static const enrolledStudents = 'Enrolled students';
  static const enrollStudents = 'Enroll students';
  static const enroll = 'Enroll';
  static const classroomFull = 'Classroom is full';
  static const full = 'Full';
  static const noClassrooms = 'No classrooms yet';
  static const noStudents = 'No students enrolled';
  static const noCurricula = 'No curricula yet';
  static const addCurriculum = 'Add curriculum';
  static const curriculumName = 'Curriculum name *';
  static const createClassroom = 'Create Classroom';
  static const updateClassroom = 'Save classroom';
  static const editClassroomAction = 'Edit Classroom';
  static const removeStudent = 'Remove student';
  static const removeStudentMessage = 'Remove this student from the classroom?';
  static const saved = 'Classroom saved';
  static const studentRemoved = 'Student removed';
  static const studentsEnrolled = 'Students enrolled';
  static const curriculumAdded = 'Curriculum added';
  static const duplicate =
      'A classroom or curriculum with this name already exists.';
  static const maxBelowEnrolled =
      'Max size cannot be lower than enrolled students.';
  static const selectRequired = 'Please make a selection';
  static const unassignedStudents = 'Unassigned students';
  static const seatsLeft = 'seats left';
  static const searchUnassigned = 'Search unassigned students';
  static String title(String name) => 'Class $name';
  static String teacherLine(String name) => 'Teacher: $name';
  static String supervisorLine(String name) => 'Supervisor: $name';
  static const teacherLabel = 'Teacher';
  static const supervisorLabel = 'Supervisor';
  static const curriculumLabel = 'Curriculum';
  static const capacity = 'Capacity';
  static String fullBadge(int enrolled, int max) => '$enrolled/$max · Full';
  static const showAll = 'Show all students';
  static const noUnassigned = 'Every active student already has a classroom.';
  static String enrollCount(int n) => n == 0 ? 'Enroll' : 'Enroll $n';
  static String seats(int n) => n == 1 ? '1 seat left' : '$n seats left';
  static const fullMessage =
      'This classroom is full. Raise the max size to enroll more students.';
  static const add = 'Add';
  static const curricula = 'Curricula';
  static String studentId(int id) => 'ID $id';
  static const nameTooLong = 'At most 20 characters';
  static const nameHint = 'e.g. 5B';
  static const nameHelp = 'Shown to staff, for example Class 5A';
  static const sizeHelp = 'Students allowed (1 to 50)';
  static const decrease = 'Decrease';
  static const increase = 'Increase';
  static const chooseTeacher = 'Choose a teacher';
  static const chooseSupervisor = 'Choose a supervisor';
  static const chooseCurriculum = 'Choose a curriculum';
}
