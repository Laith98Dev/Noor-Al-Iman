import 'classroom.dart';
import 'student.dart';

class AdminDashboard {
  const AdminDashboard({
    required this.students,
    required this.classrooms,
    this.attendanceRateMonth,
  });

  final int? students;
  final int? classrooms;
  final double? attendanceRateMonth;

  factory AdminDashboard.fromJson(Map<String, dynamic> json) => AdminDashboard(
    students: (json['students'] as num?)?.toInt(),
    classrooms: (json['classrooms'] as num?)?.toInt(),
    attendanceRateMonth: (json['attendance_rate_month'] as num?)?.toDouble(),
  );
}

class TeacherDashboard {
  const TeacherDashboard({required this.classrooms, required this.todayMarked});

  final List<Classroom> classrooms;
  final bool todayMarked;

  factory TeacherDashboard.fromJson(Map<String, dynamic> json) =>
      TeacherDashboard(
        classrooms: (json['classrooms'] as List<dynamic>? ?? const [])
            .map((item) => Classroom.fromJson(item as Map<String, dynamic>))
            .toList(),
        todayMarked: json['today_marked'] as bool? ?? false,
      );
}

class SupervisorDashboard {
  const SupervisorDashboard({
    required this.classrooms,
    required this.needsAttention,
  });

  final List<Classroom> classrooms;
  final List<StudentSummary> needsAttention;

  factory SupervisorDashboard.fromJson(Map<String, dynamic> json) =>
      SupervisorDashboard(
        classrooms: (json['classrooms'] as List<dynamic>? ?? const [])
            .map((item) => Classroom.fromJson(item as Map<String, dynamic>))
            .toList(),
        needsAttention: (json['needs_attention'] as List<dynamic>? ?? const [])
            .map(
              (item) => StudentSummary.fromJson(item as Map<String, dynamic>),
            )
            .toList(),
      );
}
