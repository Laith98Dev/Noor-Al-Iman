import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:noor_al_iman/core/network/api_exception.dart';
import 'package:noor_al_iman/data/models/classroom.dart';
import 'package:noor_al_iman/data/models/ref.dart';
import 'package:noor_al_iman/data/repositories/classroom_repository.dart';
import 'package:noor_al_iman/data/repositories/lookup_repository.dart';
import 'package:noor_al_iman/providers/classroom_provider.dart';
import 'package:noor_al_iman/providers/lookup_provider.dart';

class _MockClassrooms extends Mock implements ClassroomRepository {}

class _MockLookups extends Mock implements LookupRepository {}

const _ref = Ref(id: 1, name: 'X');

Classroom _room(int id, {int enrolled = 3, int max = 20}) => Classroom(
  id: id,
  name: 'R$id',
  maxSize: max,
  enrolledCount: enrolled,
  isFull: enrolled >= max,
  teacher: _ref,
  supervisor: _ref,
  curriculum: _ref,
);

void main() {
  group('ClassroomProvider', () {
    late _MockClassrooms repo;
    late ClassroomProvider provider;

    setUp(() {
      repo = _MockClassrooms();
      provider = ClassroomProvider(repo);
    });

    test('loads classrooms', () async {
      when(
        () => repo.getClassrooms(),
      ).thenAnswer((_) async => [_room(1), _room(2)]);

      await provider.loadClassrooms();

      expect(provider.classrooms, hasLength(2));
      expect(provider.isLoading, isFalse);
      expect(provider.errorMessage, isNull);
    });

    test('enroll into a full classroom reports the error', () async {
      when(() => repo.enroll(1, [7])).thenThrow(
        ApiException(
          code: 'CLASSROOM_FULL',
          message: 'This classroom is full.',
          statusCode: 409,
        ),
      );

      final ok = await provider.enroll(1, [7]);

      expect(ok, isFalse);
      expect(provider.errorMessage, 'This classroom is full.');
    });

    test('enroll reloads the details on success', () async {
      when(() => repo.enroll(1, [7])).thenAnswer((_) async {});
      when(
        () => repo.getClassroom(1),
      ).thenAnswer((_) async => _room(1, enrolled: 4));
      when(() => repo.getStudents(1)).thenAnswer((_) async => []);

      expect(await provider.enroll(1, [7]), isTrue);
      expect(provider.classroom?.enrolledCount, 4);
    });
  });

  group('LookupProvider', () {
    test('loads teachers, supervisors and curricula together', () async {
      final repo = _MockLookups();
      when(() => repo.getTeachers()).thenAnswer((_) async => [_ref]);
      when(() => repo.getSupervisors()).thenAnswer((_) async => [_ref, _ref]);
      when(() => repo.getCurricula()).thenAnswer((_) async => []);
      final provider = LookupProvider(repo);

      await provider.loadClassroomLookups();

      expect(provider.teachers, hasLength(1));
      expect(provider.supervisors, hasLength(2));
      expect(provider.curricula, isEmpty);
    });
  });
}
