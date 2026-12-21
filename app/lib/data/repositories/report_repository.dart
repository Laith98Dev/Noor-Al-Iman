import '../../core/network/api_client.dart';
import '../models/report_models.dart';
import '../models/student.dart';

class ReportRepository {
  ReportRepository(this._api);

  final ApiClient _api;

  Future<ReportData> load({String? from, String? to}) async {
    final query = {'from': from, 'to': to};
    final responses = await Future.wait([
      _api.get('/reports/attendance-summary', query: query),
      _api.get('/reports/students-without-gifts', query: query),
      _api.get('/reports/classes-above-average', query: query),
      _api.get('/reports/memorization-count', query: query),
    ]);
    return ReportData(
      attendance: (responses[0] as List<dynamic>)
          .map(
            (item) => AttendanceSummary.fromJson(item as Map<String, dynamic>),
          )
          .toList(),
      studentsWithoutGifts: (responses[1] as List<dynamic>)
          .map((item) => StudentSummary.fromJson(item as Map<String, dynamic>))
          .toList(),
      classesAboveAverage: ClassesAboveAverageReport.fromJson(
        responses[2] as Map<String, dynamic>,
      ),
      memorizationCount: (responses[3] as Map<String, dynamic>)['count'] as int,
    );
  }
}
