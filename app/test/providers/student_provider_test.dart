import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:noor_al_iman/core/network/api_exception.dart';
import 'package:noor_al_iman/data/models/ref.dart';
import 'package:noor_al_iman/data/models/student.dart';
import 'package:noor_al_iman/data/repositories/student_repository.dart';
import 'package:noor_al_iman/providers/student_provider.dart';

class _MockRepo extends Mock implements StudentRepository {}

StudentSummary _student(int id, int classId, String className) =>
    StudentSummary(
      id: id,
      firstName: 'S$id',
      lastName: 'Test',
      isActive: true,
      classroom: Ref(id: classId, name: className),
    );

void main() {
  late _MockRepo repo;
  late StudentProvider provider;

  setUpAll(() {
    registerFallbackValue(
      const StudentInput(firstName: 'a', lastName: 'b', zipCode: '1'),
    );
  });

  setUp(() {
    repo = _MockRepo();
    provider = StudentProvider(repo);
  });

  test('load fills the list and classroom chips, filter narrows it', () async {
    when(() => repo.list(search: any(named: 'search'))).thenAnswer(
      (_) async => [
        _student(1, 2, '2C'),
        _student(2, 1, '1A'),
        _student(3, 1, '1A'),
      ],
    );

    await provider.load();

    expect(provider.students, hasLength(3));
    expect(provider.classroomChips.map((c) => c.name), ['1A', '2C']);
    provider.setClassroomFilter(1);
    expect(provider.visible.map((s) => s.id), [2, 3]);
  });

  test('load error sets errorMessage', () async {
    when(() => repo.list(search: any(named: 'search'))).thenThrow(
      ApiException(code: 'NO_CONNECTION', message: 'No internet connection'),
    );

    await provider.load();

    expect(provider.errorMessage, 'No internet connection');
    expect(provider.isLoading, isFalse);
  });

  test('delete with attendance returns hasAttendance', () async {
    when(() => repo.delete(7)).thenThrow(
      ApiException(
        code: 'STUDENT_HAS_ATTENDANCE',
        message: 'x',
        statusCode: 409,
      ),
    );

    expect(await provider.delete(7), DeleteOutcome.hasAttendance);
  });

  test('save keeps field errors from a 422', () async {
    when(() => repo.create(any())).thenThrow(
      ApiException(
        code: 'VALIDATION_FAILED',
        message: 'Please check the highlighted fields.',
        statusCode: 422,
        fields: {'zip_code': 'This zip code is not in our list.'},
      ),
    );

    final saved = await provider.save(
      const StudentInput(firstName: 'Ali', lastName: 'Odeh', zipCode: '99999'),
    );

    expect(saved, isNull);
    expect(provider.fieldErrors['zip_code'], isNotNull);
    expect(provider.isSaving, isFalse);
  });

  test('the teacher home list ignores the Students tab search', () async {
    when(() => repo.list(search: 'sara'))
        .thenAnswer((_) async => [_student(14, 4, '4A')]);
    when(() => repo.list())
        .thenAnswer((_) async => [_student(7, 1, '1A'), _student(14, 4, '4A')]);
    provider.search = 'sara';
    await provider.load();

    await provider.loadAll();

    expect(provider.students, hasLength(1));
    expect(provider.all, hasLength(2));
  });

  test('showClassroom clears the search and filters to that class', () async {
    when(() => repo.list())
        .thenAnswer((_) async => [_student(7, 1, '1A'), _student(14, 4, '4A')]);
    await provider.loadAll();
    provider.search = 'sara';

    provider.showClassroom(4);

    expect(provider.search, isEmpty);
    expect(provider.visible.map((s) => s.id), [14]);
  });
}
