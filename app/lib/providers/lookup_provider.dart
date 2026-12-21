import 'package:flutter/foundation.dart';

import '../core/network/api_exception.dart';
import '../data/models/ref.dart';
import '../data/repositories/lookup_repository.dart';

class LookupProvider extends ChangeNotifier {
  LookupProvider(this._repository);
  final LookupRepository _repository;
  bool isLoading = false;
  String? errorMessage;
  Map<String, String> fieldErrors = {};
  List<Ref> teachers = [], supervisors = [], curricula = [];

  Future<void> loadClassroomLookups() => _run(() async {
    final values = await Future.wait([
      _repository.getTeachers(),
      _repository.getSupervisors(),
      _repository.getCurricula(),
    ]);
    teachers = values[0];
    supervisors = values[1];
    curricula = values[2];
  });
  Future<void> loadCurricula() => _run(() async {
    curricula = await _repository.getCurricula();
  });
  Future<bool> createCurriculum(String name) async {
    await _run(() async {
      final item = await _repository.createCurriculum(name);
      curricula = [...curricula, item];
    });
    return errorMessage == null;
  }

  Future<void> _run(Future<void> Function() action) async {
    isLoading = true;
    errorMessage = null;
    fieldErrors = {};
    notifyListeners();
    try {
      await action();
    } on ApiException catch (e) {
      errorMessage = e.message;
      fieldErrors = e.fields;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
