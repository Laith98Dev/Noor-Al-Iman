import 'ref.dart';

class Classroom {
  const Classroom({
    required this.id,
    required this.name,
    required this.maxSize,
    required this.enrolledCount,
    required this.isFull,
    required this.teacher,
    required this.supervisor,
    required this.curriculum,
    this.attendanceRateWeek,
  });

  final int id;
  final String name;
  final int maxSize;
  final int enrolledCount;
  final bool isFull;
  final Ref teacher;
  final Ref supervisor;
  final Ref curriculum;
  final double? attendanceRateWeek;

  factory Classroom.fromJson(Map<String, dynamic> json) => Classroom(
    id: json['id'] as int,
    name: json['name'] as String,
    maxSize: json['max_size'] as int,
    enrolledCount: json['enrolled_count'] as int,
    isFull: json['is_full'] as bool,
    teacher: Ref.fromJson(json['teacher'] as Map<String, dynamic>),
    supervisor: Ref.fromJson(json['supervisor'] as Map<String, dynamic>),
    curriculum: Ref.fromJson(json['curriculum'] as Map<String, dynamic>),
    attendanceRateWeek: (json['attendance_rate_week'] as num?)?.toDouble(),
  );
}

class ClassroomInput {
  const ClassroomInput({
    required this.name,
    required this.maxSize,
    required this.teacherId,
    required this.supervisorId,
    required this.curriculumId,
  });
  final String name;
  final int maxSize;
  final int teacherId;
  final int supervisorId;
  final int curriculumId;
  Map<String, dynamic> toJson() => {
    'name': name,
    'max_size': maxSize,
    'teacher_id': teacherId,
    'supervisor_id': supervisorId,
    'curriculum_id': curriculumId,
  };
}
