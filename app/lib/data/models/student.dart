import 'ref.dart';

class LastMemorization {
  const LastMemorization({required this.surahName, required this.date});

  final String surahName;
  final String date;

  factory LastMemorization.fromJson(Map<String, dynamic> json) =>
      LastMemorization(
        surahName: json['surah_name'] as String,
        date: json['date'] as String,
      );
}

class StudentSummary {
  const StudentSummary({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.isActive,
    this.classroom,
    this.lastMemorization,
    this.todayStatus,
    this.absencesMonth,
  });

  final int id;
  final String firstName;
  final String lastName;
  final bool isActive;
  final Ref? classroom;
  final LastMemorization? lastMemorization;
  final String? todayStatus;
  final int? absencesMonth;

  String get fullName => '$firstName $lastName';

  String get initials =>
      '${firstName.isNotEmpty ? firstName[0] : ''}${lastName.isNotEmpty ? lastName[0] : ''}'
          .toUpperCase();

  factory StudentSummary.fromJson(Map<String, dynamic> json) => StudentSummary(
    id: json['id'] as int,
    firstName: json['first_name'] as String,
    lastName: json['last_name'] as String,
    isActive: json['is_active'] as bool,
    classroom: Ref.maybe(json['classroom']),
    lastMemorization: json['last_memorization'] is Map<String, dynamic>
        ? LastMemorization.fromJson(json['last_memorization'])
        : null,
    todayStatus: json['today_status'] as String?,
    absencesMonth: json['absences_month'] as int?,
  );
}

class StudentStats {
  const StudentStats({
    required this.memorizationCount,
    required this.attendanceRate,
    required this.giftsCount,
  });

  final int memorizationCount;
  final double? attendanceRate;
  final int giftsCount;

  factory StudentStats.fromJson(Map<String, dynamic> json) => StudentStats(
    memorizationCount: json['memorization_count'] as int,
    attendanceRate: (json['attendance_rate'] as num?)?.toDouble(),
    giftsCount: json['gifts_count'] as int,
  );
}

class Student {
  const Student({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.isActive,
    required this.zipCode,
    required this.stats,
    this.birthDate,
    this.age,
    this.gender,
    this.phone,
    this.street,
    this.city,
    this.classroom,
  });

  final int id;
  final String firstName;
  final String lastName;
  final String? birthDate;
  final int? age;
  final String? gender;
  final String? phone;
  final String? street;
  final String zipCode;
  final String? city;
  final bool isActive;
  final Ref? classroom;
  final StudentStats stats;

  String get fullName => '$firstName $lastName';

  String get initials =>
      '${firstName.isNotEmpty ? firstName[0] : ''}${lastName.isNotEmpty ? lastName[0] : ''}'
          .toUpperCase();

  factory Student.fromJson(Map<String, dynamic> json) => Student(
    id: json['id'] as int,
    firstName: json['first_name'] as String,
    lastName: json['last_name'] as String,
    birthDate: json['birth_date'] as String?,
    age: json['age'] as int?,
    gender: json['gender'] as String?,
    phone: json['phone'] as String?,
    street: json['street'] as String?,
    zipCode: json['zip_code'] as String,
    city: json['city'] as String?,
    isActive: json['is_active'] as bool,
    classroom: Ref.maybe(json['classroom']),
    stats: StudentStats.fromJson(json['stats'] as Map<String, dynamic>),
  );
}

/// Body for POST and PUT /students.
class StudentInput {
  const StudentInput({
    required this.firstName,
    required this.lastName,
    required this.zipCode,
    this.birthDate,
    this.gender,
    this.phone,
    this.street,
    this.classroomId,
  });

  final String firstName;
  final String lastName;
  final String zipCode;
  final String? birthDate;
  final String? gender;
  final String? phone;
  final String? street;
  final int? classroomId;

  Map<String, dynamic> toJson() => {
    'first_name': firstName,
    'last_name': lastName,
    'zip_code': zipCode,
    'birth_date': birthDate,
    'gender': gender,
    'phone': phone,
    'street': street,
    'classroom_id': classroomId,
  };
}
