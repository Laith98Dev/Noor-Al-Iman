import 'package:flutter/foundation.dart';

import '../core/network/api_exception.dart';
import '../data/models/classroom.dart';
import '../data/models/student.dart';
import '../data/repositories/student_repository.dart';

enum DeleteOutcome { deleted, hasAttendance, failed }

class StudentProvider extends ChangeNotifier {
  StudentProvider(this._repo);

  final StudentRepository _repo;

  List<StudentSummary> students = [];
  String search = '';
  int? classroomFilter;
  bool isLoading = false;
  String? errorMessage;

  Student? current;
  bool isLoadingCurrent = false;
  String? currentError;

  List<Classroom> classrooms = [];
  bool isSaving = false;
  Map<String, String> fieldErrors = {};

  /// Classroom chips are built from the loaded list, so they match what the user can see.
  List<({int id, String name})> get classroomChips {
    final seen = <int, String>{};
    for (final s in _allLoaded) {
      final c = s.classroom;
      if (c != null) seen[c.id] = c.name;
    }
    final chips = [for (final e in seen.entries) (id: e.key, name: e.value)];
    chips.sort((a, b) => a.name.compareTo(b.name));
    return chips;
  }

  List<StudentSummary> _allLoaded = [];

  /// Every student the user can see, ignoring the search. Used by the teacher home.
  List<StudentSummary> get all => _allLoaded;

  List<StudentSummary> get visible => classroomFilter == null
      ? students
      : students.where((s) => s.classroom?.id == classroomFilter).toList();

  Future<void> load() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      students = await _repo.list(search: search.trim());
      if (search.trim().isEmpty) _allLoaded = students;
    } on ApiException catch (e) {
      errorMessage = e.message;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  /// Loads the full list without touching the Students tab's search.
  Future<void> loadAll() async {
    try {
      _allLoaded = await _repo.list();
      if (search.trim().isEmpty) students = _allLoaded;
      notifyListeners();
    } on ApiException catch (e) {
      errorMessage = e.message;
      notifyListeners();
    }
  }

  /// Opens the Students tab on one classroom, with no search.
  void showClassroom(int id) {
    classroomFilter = id;
    if (search.isNotEmpty) {
      search = '';
      students = _allLoaded;
    }
    notifyListeners();
  }

  void setSearch(String value) {
    search = value;
    load();
  }

  void setClassroomFilter(int? id) {
    classroomFilter = id;
    notifyListeners();
  }

  Future<void> loadStudent(int id) async {
    isLoadingCurrent = true;
    currentError = null;
    if (current?.id != id) current = null;
    notifyListeners();
    try {
      current = await _repo.get(id);
    } on ApiException catch (e) {
      currentError = e.message;
    } finally {
      isLoadingCurrent = false;
      notifyListeners();
    }
  }

  Future<void> loadClassrooms() async {
    try {
      classrooms = await _repo.classrooms();
      notifyListeners();
    } on ApiException catch (e) {
      errorMessage = e.message;
      notifyListeners();
    }
  }

  Future<String?> cityForZip(String zip) => _repo.cityForZip(zip);

  /// Creates or updates. Returns the saved student, or null with errorMessage and fieldErrors set.
  Future<Student?> save(StudentInput input, {int? id}) async {
    isSaving = true;
    errorMessage = null;
    fieldErrors = {};
    notifyListeners();
    try {
      final saved = id == null
          ? await _repo.create(input)
          : await _repo.update(id, input);
      current = saved;
      await load();
      return saved;
    } on ApiException catch (e) {
      errorMessage = e.message;
      fieldErrors = e.fields;
      return null;
    } finally {
      isSaving = false;
      notifyListeners();
    }
  }

  Future<bool> setActive(int id, bool active) async {
    try {
      current = await _repo.setActive(id, active);
      notifyListeners();
      await load();
      return true;
    } on ApiException catch (e) {
      errorMessage = e.message;
      notifyListeners();
      return false;
    }
  }

  Future<DeleteOutcome> delete(int id) async {
    try {
      await _repo.delete(id);
      current = null;
      await load();
      return DeleteOutcome.deleted;
    } on ApiException catch (e) {
      if (e.code == 'STUDENT_HAS_ATTENDANCE') {
        return DeleteOutcome.hasAttendance;
      }
      errorMessage = e.message;
      notifyListeners();
      return DeleteOutcome.failed;
    }
  }
}
