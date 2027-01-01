import 'package:flutter/foundation.dart';

import '../core/network/api_exception.dart';
import '../data/models/memorization_record.dart';
import '../data/repositories/memorization_repository.dart';

class MemorizationProvider extends ChangeNotifier {
  MemorizationProvider(this._repository);

  final MemorizationRepository _repository;
  List<MemorizationRecord> records = [];
  bool isLoading = false;
  bool isSaving = false;
  String? errorMessage;
  Map<String, String> fieldErrors = {};

  Future<void> load(int studentId) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      records = await _repository.list(studentId);
    } on ApiException catch (error) {
      errorMessage = error.message;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  /// Removes a server error once the user changes that field.
  void clearFieldError(String field) {
    if (fieldErrors.remove(field) != null) notifyListeners();
  }

  Future<MemorizationRecord?> add(
    int studentId,
    MemorizationInput input,
  ) async {
    isSaving = true;
    errorMessage = null;
    fieldErrors = {};
    notifyListeners();
    try {
      final record = await _repository.add(studentId, input);
      records = [record, ...records];
      return record;
    } on ApiException catch (error) {
      errorMessage = error.message;
      fieldErrors = error.fields;
      return null;
    } finally {
      isSaving = false;
      notifyListeners();
    }
  }
}
