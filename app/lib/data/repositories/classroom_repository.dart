import '../../core/network/api_client.dart';
import '../models/classroom.dart';
import '../models/student.dart';

class ClassroomRepository {
  ClassroomRepository(this._api);

  final ApiClient _api;

  Future<List<Classroom>> getClassrooms() async =>
      _classrooms(await _api.get('/classrooms'));

  Future<Classroom> getClassroom(int id) async => Classroom.fromJson(
    await _api.get('/classrooms/$id') as Map<String, dynamic>,
  );

  Future<List<StudentSummary>> getStudents(int classroomId) async =>
      _students(await _api.get('/classrooms/$classroomId/students'));

  Future<List<StudentSummary>> getUnassignedStudents() async =>
      _students(await _api.get('/students/unassigned'));

  Future<Classroom> save(ClassroomInput input, {int? id}) async {
    final data = id == null
        ? await _api.post('/classrooms', body: input.toJson())
        : await _api.put('/classrooms/$id', body: input.toJson());
    return Classroom.fromJson(data as Map<String, dynamic>);
  }

  Future<void> enroll(int classroomId, List<int> studentIds) => _api.post(
    '/classrooms/$classroomId/students',
    body: {'student_ids': studentIds},
  );

  Future<void> removeStudent(int classroomId, int studentId) =>
      _api.delete('/classrooms/$classroomId/students/$studentId');

  List<Classroom> _classrooms(dynamic data) => (data as List)
      .map((item) => Classroom.fromJson(item as Map<String, dynamic>))
      .toList();

  List<StudentSummary> _students(dynamic data) => (data as List)
      .map((item) => StudentSummary.fromJson(item as Map<String, dynamic>))
      .toList();
}
