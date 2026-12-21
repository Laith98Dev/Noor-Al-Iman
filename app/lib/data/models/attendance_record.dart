import 'student.dart';

class AttendanceRecord {
  const AttendanceRecord({
    required this.id,
    required this.studentId,
    required this.date,
    required this.status,
    required this.teacherId,
    this.notes,
  });

  final int id;
  final int studentId;
  final String date;
  final String status;
  final String? notes;
  final int teacherId;

  factory AttendanceRecord.fromJson(Map<String, dynamic> json) =>
      AttendanceRecord(
        id: json['id'] as int,
        studentId: json['student_id'] as int,
        date: json['date'] as String,
        status: json['status'] as String,
        notes: json['notes'] as String?,
        teacherId: json['teacher_id'] as int,
      );
}

class AttendanceRow {
  const AttendanceRow({required this.student, this.status, this.notes});

  final StudentSummary student;
  final String? status;
  final String? notes;

  AttendanceRow copyWith({
    String? status,
    String? notes,
    bool clearNotes = false,
  }) => AttendanceRow(
    student: student,
    status: status ?? this.status,
    notes: clearNotes ? null : notes ?? this.notes,
  );

  factory AttendanceRow.fromJson(Map<String, dynamic> json) => AttendanceRow(
    student: StudentSummary.fromJson(json['student'] as Map<String, dynamic>),
    status: json['status'] as String?,
    notes: json['notes'] as String?,
  );

  Map<String, dynamic> toJson() => {
    'student_id': student.id,
    'status': status,
    'notes': notes,
  };
}

class AttendanceSheet {
  const AttendanceSheet({required this.date, required this.records});

  final String date;
  final List<AttendanceRow> records;

  factory AttendanceSheet.fromJson(Map<String, dynamic> json) =>
      AttendanceSheet(
        date: json['date'] as String,
        records: (json['records'] as List<dynamic>)
            .map((item) => AttendanceRow.fromJson(item as Map<String, dynamic>))
            .toList(),
      );
}
