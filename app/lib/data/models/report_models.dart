import 'student.dart';

class AttendanceSummary {
  const AttendanceSummary({
    required this.studentId,
    required this.name,
    required this.total,
    required this.present,
    required this.absent,
    required this.late,
  });

  final int studentId;
  final String name;
  final int total;
  final int present;
  final int absent;
  final int late;

  factory AttendanceSummary.fromJson(Map<String, dynamic> json) =>
      AttendanceSummary(
        studentId: json['student_id'] as int,
        name: json['name'] as String,
        total: json['total'] as int,
        present: json['present'] as int,
        absent: json['absent'] as int,
        late: json['late'] as int,
      );
}

class ClassAboveAverage {
  const ClassAboveAverage({
    required this.id,
    required this.name,
    required this.totalStudents,
  });

  final int id;
  final String name;
  final int totalStudents;

  factory ClassAboveAverage.fromJson(Map<String, dynamic> json) =>
      ClassAboveAverage(
        id: json['id'] as int,
        name: json['name'] as String,
        totalStudents: json['total_students'] as int,
      );
}

class ClassesAboveAverageReport {
  const ClassesAboveAverageReport({
    required this.average,
    required this.classes,
  });

  final double average;
  final List<ClassAboveAverage> classes;

  factory ClassesAboveAverageReport.fromJson(Map<String, dynamic> json) =>
      ClassesAboveAverageReport(
        average: (json['average'] as num).toDouble(),
        classes: (json['classes'] as List<dynamic>)
            .map(
              (item) =>
                  ClassAboveAverage.fromJson(item as Map<String, dynamic>),
            )
            .toList(),
      );
}

class ReportData {
  const ReportData({
    required this.attendance,
    required this.studentsWithoutGifts,
    required this.classesAboveAverage,
    required this.memorizationCount,
  });

  final List<AttendanceSummary> attendance;
  final List<StudentSummary> studentsWithoutGifts;
  final ClassesAboveAverageReport classesAboveAverage;
  final int memorizationCount;
}
