import '../../core/network/api_client.dart';
import '../../core/network/api_exception.dart';
import '../models/classroom.dart';
import '../models/student.dart';

class StudentRepository {
  StudentRepository(this._api);

  final ApiClient _api;

  Future<List<StudentSummary>> list({String? search, int? classroomId}) async {
    final data = await _api.get(
      '/students',
      query: {'search': search, 'classroom_id': classroomId},
    );
    return (data as List)
        .map((e) => StudentSummary.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Student> get(int id) async =>
      Student.fromJson(await _api.get('/students/$id') as Map<String, dynamic>);

  Future<Student> create(StudentInput input) async => Student.fromJson(
    await _api.post('/students', body: input.toJson()) as Map<String, dynamic>,
  );

  Future<Student> update(int id, StudentInput input) async => Student.fromJson(
    await _api.put('/students/$id', body: input.toJson())
        as Map<String, dynamic>,
  );

  Future<Student> setActive(int id, bool active) async => Student.fromJson(
    await _api.patch('/students/$id/active', body: {'is_active': active})
        as Map<String, dynamic>,
  );

  Future<void> delete(int id) => _api.delete('/students/$id');

  Future<List<Classroom>> classrooms() async {
    final data = await _api.get('/classrooms');
    return (data as List)
        .map((e) => Classroom.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Returns the city for a zip code, or null when it is not in the list.
  Future<String?> cityForZip(String zip) async {
    try {
      final data = await _api.get('/zipcodes/$zip');
      return (data as Map<String, dynamic>)['city'] as String?;
    } on ApiException catch (e) {
      if (e.code == 'NOT_FOUND') return null;
      rethrow;
    }
  }
}
