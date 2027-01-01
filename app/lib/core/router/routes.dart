class Routes {
  Routes._();

  static const splash = '/splash';
  static const login = '/login';
  static const admin = '/admin';
  static const teacher = '/teacher';
  static const supervisor = '/supervisor';
  static const students = '/students';
  static const classrooms = '/classrooms';
  static const reports = '/reports';
  static const profile = '/profile';
  static const gifts = '/gifts';
  static const curricula = '/curricula';
  static const notifications = '/notifications';
  static const announcements = '/announcements';
  static const announcementNew = '/announcements/new';

  static const studentNew = '/students/new';
  static String student(int id) => '/students/$id';
  static String studentEdit(int id) => '/students/$id/edit';
  static String studentProgress(int id) => '/students/$id/progress/new';
  static String studentGift(int id) => '/students/$id/gift';

  static const classroomNew = '/classrooms/new';
  static String classroom(int id) => '/classrooms/$id';
  static String classroomEdit(int id) => '/classrooms/$id/edit';
  static String attendance(int id) => '/classrooms/$id/attendance';
}
