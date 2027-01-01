import 'package:flutter/foundation.dart';

import '../core/network/api_exception.dart';
import '../data/models/attendance_record.dart';
import '../data/models/classroom.dart';
import '../data/repositories/attendance_repository.dart';

class AttendanceProvider extends ChangeNotifier {
  AttendanceProvider(this._repository);

  final AttendanceRepository _repository;
  Classroom? classroom;
  AttendanceSheet? sheet;
  bool isLoading = false;
  bool isSaving = false;
  bool wasSaved = false;
  bool dayWasSaved = false;
  String? errorMessage;
  Map<String, String> fieldErrors = {};

  /// True when marks or notes changed since the sheet was loaded or saved.
  bool hasUnsavedChanges = false;

  int get markedCount =>
      sheet?.records.where((row) => row.status != null).length ?? 0;
  int get totalCount => sheet?.records.length ?? 0;
  bool get canSave => totalCount > 0 && markedCount == totalCount && !isSaving;
  bool get hasExistingRecords => dayWasSaved;

  Future<void> load(int classroomId, String date) async {
    isLoading = true;
    errorMessage = null;
    wasSaved = false;
    hasUnsavedChanges = false;
    notifyListeners();
    try {
      if (classroom?.id != classroomId) {
        sheet = null;
        classroom = await _repository.classroom(classroomId);
      }
      sheet = await _repository.classroomDay(classroomId, date);
      dayWasSaved = sheet!.records.any((row) => row.status != null);
    } on ApiException catch (error) {
      errorMessage = error.message;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void setStatus(int studentId, String status) {
    _replaceRow(studentId, (row) => row.copyWith(status: status));
  }

  void setNote(int studentId, String? note) {
    _replaceRow(
      studentId,
      (row) => row.copyWith(
        notes: note?.trim(),
        clearNotes: note?.trim().isEmpty ?? true,
      ),
    );
  }

  void markAllPresent() {
    final current = sheet;
    if (current == null) return;
    sheet = AttendanceSheet(
      date: current.date,
      records: current.records
          .map(
            (row) => row.status == null ? row.copyWith(status: 'Present') : row,
          )
          .toList(),
    );
    hasUnsavedChanges = true;
    notifyListeners();
  }

  Future<bool> save(int classroomId) async {
    final current = sheet;
    if (current == null || !canSave) return false;
    isSaving = true;
    errorMessage = null;
    fieldErrors = {};
    notifyListeners();
    try {
      sheet = await _repository.saveDay(classroomId, current);
      wasSaved = true;
      dayWasSaved = true;
      hasUnsavedChanges = false;
      return true;
    } on ApiException catch (error) {
      errorMessage = error.message;
      fieldErrors = error.fields;
      return false;
    } finally {
      isSaving = false;
      notifyListeners();
    }
  }

  void _replaceRow(
    int studentId,
    AttendanceRow Function(AttendanceRow) update,
  ) {
    final current = sheet;
    if (current == null) return;
    sheet = AttendanceSheet(
      date: current.date,
      records: current.records
          .map((row) => row.student.id == studentId ? update(row) : row)
          .toList(),
    );
    hasUnsavedChanges = true;
    notifyListeners();
  }
}
