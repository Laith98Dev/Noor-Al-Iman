import '../../data/models/app_user.dart';
import 'routes.dart';

/// Which role may open which path. Kept apart from go_router so it is easy to test.
class RouteAccess {
  RouteAccess._();

  static final _adminOnly = RegExp(
    r'^/(students|classrooms)/(new|\d+/edit)$|^/curricula$|^/announcements(/new)?$',
  );
  static final _teacherOnly = RegExp(r'^/students/\d+/(progress/new|gift)$');
  static final _attendance = RegExp(r'^/classrooms/\d+/attendance$');

  static bool canOpen(UserRole role, String path) {
    switch (role) {
      case UserRole.admin:
        return !_under(path, [Routes.teacher, Routes.supervisor]) &&
            !_teacherOnly.hasMatch(path);
      case UserRole.teacher:
        if (_attendance.hasMatch(path)) return true;
        return !_under(path, [
              Routes.admin,
              Routes.supervisor,
              Routes.classrooms,
              Routes.reports,
            ]) &&
            !_adminOnly.hasMatch(path);
      case UserRole.supervisor:
        return !_under(path, [Routes.admin, Routes.teacher]) &&
            !_adminOnly.hasMatch(path) &&
            !_teacherOnly.hasMatch(path) &&
            !_attendance.hasMatch(path);
    }
  }

  static bool _under(String path, List<String> prefixes) =>
      prefixes.any((p) => path == p || path.startsWith('$p/'));
}
