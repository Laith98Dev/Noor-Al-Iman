import 'package:flutter/foundation.dart';

import '../core/network/api_exception.dart';
import '../data/models/report_models.dart';
import '../data/repositories/report_repository.dart';

class ReportProvider extends ChangeNotifier {
  ReportProvider(this._repository);

  final ReportRepository _repository;

  bool isLoading = false;
  String? errorMessage;
  ReportData? report;

  Future<void> load({String? from, String? to}) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      report = await _repository.load(from: from, to: to);
    } on ApiException catch (error) {
      errorMessage = error.message;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
