import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:noor_al_iman/core/network/api_exception.dart';
import 'package:noor_al_iman/data/models/attendance_record.dart';
import 'package:noor_al_iman/data/models/classroom.dart';
import 'package:noor_al_iman/data/models/ref.dart';
import 'package:noor_al_iman/data/models/student.dart';
import 'package:noor_al_iman/data/repositories/attendance_repository.dart';
import 'package:noor_al_iman/providers/attendance_provider.dart';

class MockAttendanceRepository extends Mock implements AttendanceRepository {}

void main() {
  late MockAttendanceRepository repository;
  late AttendanceProvider provider;

  final classroom = Classroom(
    id: 1,
    name: '1A',
    maxSize: 20,
    enrolledCount: 1,
    isFull: false,
    teacher: const Ref(id: 2, name: 'Teacher'),
    supervisor: const Ref(id: 3, name: 'Supervisor'),
    curriculum: const Ref(id: 4, name: 'Curriculum'),
  );
  final sheet = AttendanceSheet(
    date: '2026-11-09',
    records: [
      const AttendanceRow(
        student: StudentSummary(
          id: 7,
          firstName: 'Adam',
          lastName: 'Haddad',
          isActive: true,
        ),
      ),
    ],
  );

  setUpAll(() {
    registerFallbackValue(sheet);
  });

  setUp(() {
    repository = MockAttendanceRepository();
    provider = AttendanceProvider(repository);
  });

  test(
    'save does not call the repository until all students are marked',
    () async {
      expect(await provider.save(1), isFalse);
      verifyNever(() => repository.saveDay(any(), any()));
    },
  );

  test('marks all students and saves a complete sheet', () async {
    when(() => repository.classroom(1)).thenAnswer((_) async => classroom);
    when(() => repository.classroomDay(1, '2026-11-09'))
        .thenAnswer((_) async => sheet);
    when(() => repository.saveDay(1, any())).thenAnswer((_) async => sheet);

    await provider.load(1, '2026-11-09');
    provider.markAllPresent();

    expect(provider.canSave, isTrue);
    expect(await provider.save(1), isTrue);
    verify(() => repository.saveDay(1, any())).called(1);
  });

  test('save exposes API validation errors', () async {
    when(() => repository.classroom(1)).thenAnswer((_) async => classroom);
    when(() => repository.classroomDay(1, '2026-11-09'))
        .thenAnswer((_) async => sheet);
    when(() => repository.saveDay(1, any())).thenThrow(
      ApiException(
        code: 'VALIDATION_FAILED',
        message: 'Check the attendance entries',
        fields: {'records': 'Invalid record'},
      ),
    );

    await provider.load(1, '2026-11-09');
    provider.markAllPresent();

    expect(await provider.save(1), isFalse);
    expect(provider.errorMessage, 'Check the attendance entries');
    expect(provider.fieldErrors['records'], 'Invalid record');
  });

  test('marking a student counts as unsaved until saved', () async {
    when(() => repository.classroom(1)).thenAnswer((_) async => classroom);
    when(() => repository.classroomDay(1, '2026-11-09'))
        .thenAnswer((_) async => sheet);
    when(() => repository.saveDay(1, any())).thenAnswer((_) async => sheet);
    await provider.load(1, '2026-11-09');
    expect(provider.hasUnsavedChanges, isFalse);

    provider.setStatus(7, 'Present');
    expect(provider.hasUnsavedChanges, isTrue);

    await provider.save(1);
    expect(provider.hasUnsavedChanges, isFalse);
  });
}
