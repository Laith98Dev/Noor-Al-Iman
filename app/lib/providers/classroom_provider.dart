import 'package:flutter/foundation.dart';

import '../core/network/api_exception.dart';
import '../data/models/classroom.dart';
import '../data/models/student.dart';
import '../data/repositories/classroom_repository.dart';

class ClassroomProvider extends ChangeNotifier {
  ClassroomProvider(this._repository);
  final ClassroomRepository _repository;
  bool isLoading = false;
  String? errorMessage;
  Map<String, String> fieldErrors = {};
  List<Classroom> classrooms = [];
  Classroom? classroom;
  List<StudentSummary> students = [];
  List<StudentSummary> unassignedStudents = [];

  Future<void> loadClassrooms() => _run(() async {
    classrooms = await _repository.getClassrooms();
  });
  Future<void> loadDetails(int id) => _run(() async {
    classroom = await _repository.getClassroom(id);
    students = await _repository.getStudents(id);
  });
  Future<void> loadUnassigned() => _run(() async {
    unassignedStudents = await _repository.getUnassignedStudents();
  });
  Future<bool> save(ClassroomInput input, {int? id}) => _runBool(() async {
    await _repository.save(input, id: id);
  });
  Future<bool> enroll(int id, List<int> studentIds) => _runBool(() async {
    await _repository.enroll(id, studentIds);
    await loadDetails(id);
  });
  Future<bool> removeStudent(int id, int studentId) => _runBool(() async {
    await _repository.removeStudent(id, studentId);
    await loadDetails(id);
  });

  Future<void> _run(Future<void> Function() action) async {
    isLoading = true;
    errorMessage = null;
    fieldErrors = {};
    notifyListeners();
    try {
      await action();
    } on ApiException catch (e) {
      errorMessage = e.message;
      fieldErrors = e.code == 'DUPLICATE' && e.fields.isEmpty
          ? {'name': e.message}
          : e.fields;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> _runBool(Future<void> Function() action) async {
    await _run(action);
    return errorMessage == null;
  }
}
