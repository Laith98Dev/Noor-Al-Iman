import 'package:flutter/foundation.dart';

import '../core/network/api_exception.dart';
import '../data/models/gift.dart';
import '../data/repositories/gift_repository.dart';

class GiftProvider extends ChangeNotifier {
  GiftProvider(this._repo);

  final GiftRepository _repo;

  List<GiftType> types = [];
  bool isLoading = false;
  String? errorMessage;

  final Map<int, List<GiftEvent>> _byStudent = {};
  int? loadingStudent;
  String? studentError;

  bool isSaving = false;

  /// Field errors from the last failed give, such as a date the server refused.
  Map<String, String> giveErrors = {};

  List<GiftEvent>? giftsOf(int studentId) => _byStudent[studentId];

  Future<void> loadTypes() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      types = await _repo.types();
    } on ApiException catch (e) {
      errorMessage = e.message;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  /// Returns null on success, or the error message.
  Future<String?> addType(String name) async {
    try {
      final type = await _repo.addType(name);
      types = [...types, type]..sort((a, b) => a.name.compareTo(b.name));
      notifyListeners();
      return null;
    } on ApiException catch (e) {
      return e.message;
    }
  }

  Future<void> loadStudentGifts(int studentId) async {
    loadingStudent = studentId;
    studentError = null;
    notifyListeners();
    try {
      _byStudent[studentId] = await _repo.forStudent(studentId);
    } on ApiException catch (e) {
      studentError = e.message;
    } finally {
      loadingStudent = null;
      notifyListeners();
    }
  }

  /// Returns null on success, or the error message.
  Future<String?> give(int studentId, String typeName, String date) async {
    isSaving = true;
    giveErrors = {};
    notifyListeners();
    try {
      final event = await _repo.give(studentId, typeName, date);
      _byStudent[studentId] = [event, ...?_byStudent[studentId]];
      types = [
        for (final t in types)
          t.name == typeName
              ? GiftType(name: t.name, timesGiven: t.timesGiven + 1)
              : t,
      ];
      return null;
    } on ApiException catch (e) {
      giveErrors = e.fields;
      return e.fields['date'] ?? e.fields['type_name'] ?? e.message;
    } finally {
      isSaving = false;
      notifyListeners();
    }
  }

  void clearGiveErrors() {
    if (giveErrors.isEmpty) return;
    giveErrors = {};
    notifyListeners();
  }
}
