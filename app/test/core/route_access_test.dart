import 'package:flutter_test/flutter_test.dart';
import 'package:noor_al_iman/core/router/route_access.dart';
import 'package:noor_al_iman/data/models/app_user.dart';

void main() {
  group('RouteAccess', () {
    test('admin manages students and classrooms but not teacher actions', () {
      expect(RouteAccess.canOpen(UserRole.admin, '/students/new'), isTrue);
      expect(RouteAccess.canOpen(UserRole.admin, '/classrooms/3/edit'), isTrue);
      expect(
        RouteAccess.canOpen(UserRole.admin, '/classrooms/3/attendance'),
        isTrue,
      );
      expect(RouteAccess.canOpen(UserRole.admin, '/students/7/gift'), isFalse);
      expect(RouteAccess.canOpen(UserRole.admin, '/teacher'), isFalse);
    });

    test('teacher takes attendance and adds progress only', () {
      expect(
        RouteAccess.canOpen(UserRole.teacher, '/classrooms/1/attendance'),
        isTrue,
      );
      expect(
        RouteAccess.canOpen(UserRole.teacher, '/students/7/progress/new'),
        isTrue,
      );
      expect(RouteAccess.canOpen(UserRole.teacher, '/students/7'), isTrue);
      expect(RouteAccess.canOpen(UserRole.teacher, '/classrooms'), isFalse);
      expect(RouteAccess.canOpen(UserRole.teacher, '/classrooms/1'), isFalse);
      expect(RouteAccess.canOpen(UserRole.teacher, '/reports'), isFalse);
      expect(RouteAccess.canOpen(UserRole.teacher, '/students/new'), isFalse);
    });

    test('supervisor is read only', () {
      expect(RouteAccess.canOpen(UserRole.supervisor, '/classrooms/1'), isTrue);
      expect(RouteAccess.canOpen(UserRole.supervisor, '/reports'), isTrue);
      expect(
        RouteAccess.canOpen(UserRole.supervisor, '/classrooms/1/attendance'),
        isFalse,
      );
      expect(
        RouteAccess.canOpen(UserRole.supervisor, '/students/7/edit'),
        isFalse,
      );
      expect(RouteAccess.canOpen(UserRole.supervisor, '/curricula'), isFalse);
    });
  });

  test('only the admin opens announcements, everyone opens the inbox', () {
    expect(RouteAccess.canOpen(UserRole.admin, '/announcements'), isTrue);
    expect(RouteAccess.canOpen(UserRole.admin, '/announcements/new'), isTrue);
    expect(RouteAccess.canOpen(UserRole.teacher, '/announcements'), isFalse);
    expect(
      RouteAccess.canOpen(UserRole.supervisor, '/announcements/new'),
      isFalse,
    );
    for (final role in UserRole.values) {
      expect(RouteAccess.canOpen(role, '/notifications'), isTrue);
    }
  });
}
