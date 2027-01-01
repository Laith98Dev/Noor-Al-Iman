import '../../core/network/api_client.dart';
import '../models/attendance_record.dart';
import '../models/classroom.dart';

class AttendanceRepository {
  AttendanceRepository(this._api);

  final ApiClient _api;

  Future<Classroom> classroom(int classroomId) async {
    final data = await _api.get('/classrooms/$classroomId');
    return Classroom.fromJson(data as Map<String, dynamic>);
  }

  Future<AttendanceSheet> classroomDay(int classroomId, String date) async {
    final data = await _api.get(
      '/classrooms/$classroomId/attendance',
      query: {'date': date},
    );
    return AttendanceSheet.fromJson(data as Map<String, dynamic>);
  }

  Future<AttendanceSheet> saveDay(
    int classroomId,
    AttendanceSheet sheet,
  ) async {
    final data = await _api.put(
      '/classrooms/$classroomId/attendance',
      body: {
        'date': sheet.date,
        'records': sheet.records.map((row) => row.toJson()).toList(),
      },
    );
    return AttendanceSheet.fromJson(data as Map<String, dynamic>);
  }

  Future<List<AttendanceRecord>> studentHistory(
    int studentId,
    String? from,
    String? to,
  ) async {
    final data = await _api.get(
      '/students/$studentId/attendance',
      query: {'from': from, 'to': to},
    );
    return (data as List<dynamic>)
        .map((item) => AttendanceRecord.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}
