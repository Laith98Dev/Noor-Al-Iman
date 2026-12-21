import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:noor_al_iman/core/network/api_exception.dart';
import 'package:noor_al_iman/data/models/attendance_record.dart';
import 'package:noor_al_iman/data/repositories/attendance_repository.dart';
import 'package:noor_al_iman/providers/student_history_provider.dart';

class _MockRepo extends Mock implements AttendanceRepository {}

AttendanceRecord _r(int id, String status) => AttendanceRecord(
  id: id,
  studentId: 7,
  date: '2026-12-0$id',
  status: status,
  teacherId: 2,
);

void main() {
  test('counts statuses for the loaded student', () async {
    final repo = _MockRepo();
    when(() => repo.studentHistory(7, null, null)).thenAnswer(
      (_) async => [_r(3, 'Present'), _r(2, 'Late'), _r(1, 'Present')],
    );
    final provider = StudentHistoryProvider(repo);

    await provider.load(7);

    expect(provider.studentId, 7);
    expect(provider.countOf('Present'), 2);
    expect(provider.countOf('Absent'), 0);
  });

  test('error clears loading and keeps the message', () async {
    final repo = _MockRepo();
    when(() => repo.studentHistory(7, null, null)).thenThrow(
      ApiException(
        code: 'FORBIDDEN',
        message: 'You do not have access to this.',
      ),
    );
    final provider = StudentHistoryProvider(repo);

    await provider.load(7);

    expect(provider.isLoading, isFalse);
    expect(provider.errorMessage, 'You do not have access to this.');
  });
}
