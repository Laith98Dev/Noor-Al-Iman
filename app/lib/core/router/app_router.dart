import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../providers/auth_provider.dart';
import '../../screens/admin/admin_dashboard_screen.dart';
import '../../screens/attendance/take_attendance_screen.dart';
import '../../screens/auth/login_screen.dart';
import '../../screens/auth/splash_screen.dart';
import '../../screens/classrooms/classroom_details_screen.dart';
import '../../screens/classrooms/classroom_form_screen.dart';
import '../../screens/classrooms/classrooms_list_screen.dart';
import '../../screens/classrooms/curricula_screen.dart';
import '../../screens/gifts/gift_catalog_screen.dart';
import '../../screens/gifts/give_gift_screen.dart';
import '../../screens/memorization/add_progress_screen.dart';
import '../../screens/notifications/announcement_form_screen.dart';
import '../../screens/notifications/announcements_screen.dart';
import '../../screens/notifications/inbox_screen.dart';
import '../../screens/profile/profile_screen.dart';
import '../../screens/reports/reports_screen.dart';
import '../../screens/students/student_form_screen.dart';
import '../../screens/students/student_profile_screen.dart';
import '../../screens/students/students_list_screen.dart';
import '../../screens/supervisor/supervisor_dashboard_screen.dart';
import '../../screens/teacher/teacher_home_screen.dart';
import '../../widgets/main_scaffold.dart';
import 'route_access.dart';
import 'routes.dart';

GoRouter buildRouter(AuthProvider auth) {
  int id(GoRouterState state, [String name = 'id']) =>
      int.parse(state.pathParameters[name]!);

  NoTransitionPage<void> tab(Widget child) => NoTransitionPage(child: child);

  return GoRouter(
    initialLocation: Routes.splash,
    refreshListenable: auth,
    redirect: (context, state) {
      final path = state.uri.path;
      switch (auth.status) {
        case AuthStatus.unknown:
          return path == Routes.splash ? null : Routes.splash;
        case AuthStatus.unauthenticated:
          return path == Routes.login ? null : Routes.login;
        case AuthStatus.authenticated:
          final role = auth.role!;
          if (path == Routes.splash || path == Routes.login) {
            return role.homePath;
          }
          return RouteAccess.canOpen(role, path) ? null : role.homePath;
      }
    },
    routes: [
      GoRoute(path: Routes.splash, builder: (_, _) => const SplashScreen()),
      GoRoute(path: Routes.login, builder: (_, _) => const LoginScreen()),
      ShellRoute(
        builder: (_, _, child) => MainScaffold(child: child),
        routes: [
          GoRoute(
            path: Routes.admin,
            pageBuilder: (_, _) => tab(const AdminDashboardScreen()),
          ),
          GoRoute(
            path: Routes.teacher,
            pageBuilder: (_, _) => tab(const TeacherHomeScreen()),
          ),
          GoRoute(
            path: Routes.supervisor,
            pageBuilder: (_, _) => tab(const SupervisorDashboardScreen()),
          ),
          GoRoute(
            path: Routes.students,
            pageBuilder: (_, _) => tab(const StudentsListScreen()),
          ),
          GoRoute(
            path: Routes.classrooms,
            pageBuilder: (_, _) => tab(const ClassroomsListScreen()),
          ),
          GoRoute(
            path: Routes.reports,
            pageBuilder: (_, _) => tab(const ReportsScreen()),
          ),
          GoRoute(
            path: Routes.profile,
            pageBuilder: (_, _) => tab(const ProfileScreen()),
          ),
        ],
      ),
      GoRoute(
        path: Routes.studentNew,
        builder: (_, _) => const StudentFormScreen(),
      ),
      GoRoute(
        path: '/students/:id',
        builder: (_, s) => StudentProfileScreen(studentId: id(s)),
        routes: [
          GoRoute(
            path: 'edit',
            builder: (_, s) => StudentFormScreen(studentId: id(s)),
          ),
          GoRoute(
            path: 'progress/new',
            builder: (_, s) => AddProgressScreen(studentId: id(s)),
          ),
          GoRoute(
            path: 'gift',
            builder: (_, s) => GiveGiftScreen(studentId: id(s)),
          ),
        ],
      ),
      GoRoute(
        path: Routes.classroomNew,
        builder: (_, _) => const ClassroomFormScreen(),
      ),
      GoRoute(
        path: '/classrooms/:id',
        builder: (_, s) => ClassroomDetailsScreen(classroomId: id(s)),
        routes: [
          GoRoute(
            path: 'edit',
            builder: (_, s) => ClassroomFormScreen(classroomId: id(s)),
          ),
          GoRoute(
            path: 'attendance',
            builder: (_, s) => TakeAttendanceScreen(classroomId: id(s)),
          ),
        ],
      ),
      GoRoute(path: Routes.gifts, builder: (_, _) => const GiftCatalogScreen()),
      GoRoute(
        path: Routes.curricula,
        builder: (_, _) => const CurriculaScreen(),
      ),
      GoRoute(
        path: Routes.notifications,
        builder: (_, _) => const InboxScreen(),
      ),
      GoRoute(
        path: Routes.announcements,
        builder: (_, _) => const AnnouncementsScreen(),
      ),
      GoRoute(
        path: Routes.announcementNew,
        builder: (_, _) => const AnnouncementFormScreen(),
      ),
    ],
  );
}
