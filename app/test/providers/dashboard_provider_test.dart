import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:noor_al_iman/data/models/app_user.dart';
import 'package:noor_al_iman/data/models/dashboard.dart';
import 'package:noor_al_iman/data/repositories/dashboard_repository.dart';
import 'package:noor_al_iman/providers/dashboard_provider.dart';

class _DashboardRepository extends Mock implements DashboardRepository {}

void main() {
  late _DashboardRepository repository;
  late DashboardProvider provider;

  setUp(() {
    repository = _DashboardRepository();
    provider = DashboardProvider(repository);
  });

  test('loads the admin dashboard', () async {
    when(() => repository.admin()).thenAnswer(
      (_) async => const AdminDashboard(
        students: 30,
        classrooms: 4,
        attendanceRateMonth: .92,
      ),
    );

    await provider.load(UserRole.admin);

    expect(provider.isLoading, isFalse);
    expect(provider.errorMessage, isNull);
    expect(provider.adminDashboard?.students, 30);
    verify(() => repository.admin()).called(1);
  });
}
