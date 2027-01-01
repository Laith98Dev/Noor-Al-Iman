import 'package:flutter_test/flutter_test.dart';
import 'package:noor_al_iman/data/models/app_user.dart';
import 'package:noor_al_iman/data/models/attendance_record.dart';
import 'package:noor_al_iman/data/models/classroom.dart';
import 'package:noor_al_iman/data/models/student.dart';

void main() {
  test('AppUser from API', () {
    final user = AppUser.fromJson({
      'id': 2,
      'first_name': 'Yahya',
      'last_name': 'Mansour',
      'email': 'teacher1@nooraliman.jo',
      'role': 'teacher',
    });
    expect(user.role, UserRole.teacher);
    expect(user.initials, 'YM');
    expect(user.role.homePath, '/teacher');
  });

  test('StudentSummary with null classroom', () {
    final s = StudentSummary.fromJson({
      'id': 37,
      'first_name': 'Test',
      'last_name': 'Student',
      'is_active': true,
      'classroom': null,
      'last_memorization': {'surah_name': 'Al-Ikhlas', 'date': '2026-12-10'},
      'today_status': null,
    });
    expect(s.classroom, isNull);
    expect(s.lastMemorization?.surahName, 'Al-Ikhlas');
  });

  test('Student detail and Classroom', () {
    final student = Student.fromJson({
      'id': 7,
      'first_name': 'Ahmad',
      'last_name': 'Momani',
      'birth_date': '2013-10-24',
      'age': 13,
      'gender': 'Male',
      'phone': '0777062880',
      'street': 'Street 20',
      'zip_code': '19110',
      'city': 'Salt',
      'is_active': true,
      'classroom': {'id': 1, 'name': '1A'},
      'stats': {
        'memorization_count': 3,
        'attendance_rate': 0.9,
        'gifts_count': 1,
      },
    });
    expect(student.stats.attendanceRate, 0.9);
    expect(student.classroom?.name, '1A');

    final room = Classroom.fromJson({
      'id': 1,
      'name': '1A',
      'max_size': 20,
      'enrolled_count': 8,
      'is_full': false,
      'teacher': {'id': 2, 'name': 'Yahya Mansour'},
      'supervisor': {'id': 5, 'name': 'Huda Nasser'},
      'curriculum': {'id': 1, 'name': 'Juz Amma'},
    });
    expect(room.teacher.name, 'Yahya Mansour');
    expect(room.attendanceRateWeek, isNull);
  });

  test('Attendance sheet maps student rows', () {
    final sheet = AttendanceSheet.fromJson({
      'date': '2026-11-09',
      'records': [
        {
          'student': {
            'id': 7,
            'first_name': 'Adam',
            'last_name': 'Haddad',
            'is_active': true,
            'classroom': {'id': 1, 'name': '1A'},
          },
          'status': 'Present',
          'notes': null,
        },
      ],
    });
    expect(sheet.records.single.student.fullName, 'Adam Haddad');
    expect(sheet.records.single.toJson()['status'], 'Present');
  });
}
