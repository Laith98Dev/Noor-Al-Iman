import 'package:flutter/foundation.dart';

import '../core/network/api_exception.dart';
import '../data/models/app_user.dart';
import '../data/models/dashboard.dart';
import '../data/repositories/dashboard_repository.dart';

class DashboardProvider extends ChangeNotifier {
  DashboardProvider(this._repository);

  final DashboardRepository _repository;
  bool isLoading = false;
  String? errorMessage;
  AdminDashboard? adminDashboard;
  TeacherDashboard? teacherDashboard;
  SupervisorDashboard? supervisorDashboard;

  bool hasDataFor(UserRole role) => switch (role) {
    UserRole.admin => adminDashboard != null,
    UserRole.teacher => teacherDashboard != null,
    UserRole.supervisor => supervisorDashboard != null,
  };

  Future<void> load(UserRole role) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      switch (role) {
        case UserRole.admin:
          adminDashboard = await _repository.admin();
        case UserRole.teacher:
          teacherDashboard = await _repository.teacher();
        case UserRole.supervisor:
          supervisorDashboard = await _repository.supervisor();
      }
    } on ApiException catch (error) {
      errorMessage = error.message;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
