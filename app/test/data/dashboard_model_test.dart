import 'package:flutter_test/flutter_test.dart';
import 'package:noor_al_iman/data/models/dashboard.dart';

void main() {
  test('parses the teacher dashboard response', () {
    final dashboard = TeacherDashboard.fromJson({
      'today_marked': true,
      'classrooms': [
        {
          'id': 1,
          'name': '1A',
          'max_size': 20,
          'enrolled_count': 8,
          'is_full': false,
          'teacher': {'id': 2, 'name': 'Yahya Mansour'},
          'supervisor': {'id': 3, 'name': 'Huda Nasser'},
          'curriculum': {'id': 4, 'name': 'Juz Amma'},
        },
      ],
    });

    expect(dashboard.todayMarked, isTrue);
    expect(dashboard.classrooms.single.name, '1A');
  });
}
