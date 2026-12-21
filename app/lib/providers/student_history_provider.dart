import 'package:flutter/foundation.dart';

import '../core/network/api_exception.dart';
import '../data/models/attendance_record.dart';
import '../data/repositories/attendance_repository.dart';

/// Attendance history shown on the student profile.
class StudentHistoryProvider extends ChangeNotifier {
  StudentHistoryProvider(this._repository);

  final AttendanceRepository _repository;

  int? studentId;
  List<AttendanceRecord> attendance = [];
  bool isLoading = false;
  String? errorMessage;

  int countOf(String status) =>
      attendance.where((r) => r.status == status).length;

  Future<void> load(int id) async {
    if (studentId != id) attendance = [];
    studentId = id;
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      attendance = await _repository.studentHistory(id, null, null);
    } on ApiException catch (e) {
      errorMessage = e.message;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
