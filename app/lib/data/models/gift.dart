import 'ref.dart';

class GiftType {
  const GiftType({required this.name, required this.timesGiven});

  final String name;
  final int timesGiven;

  factory GiftType.fromJson(Map<String, dynamic> json) => GiftType(
    name: json['name'] as String,
    timesGiven: json['times_given'] as int,
  );
}

class GiftEvent {
  const GiftEvent({
    required this.giftId,
    required this.giftName,
    required this.studentId,
    required this.teacher,
    required this.date,
  });

  final int giftId;
  final String giftName;
  final int studentId;
  final Ref teacher;
  final String date;

  factory GiftEvent.fromJson(Map<String, dynamic> json) => GiftEvent(
    giftId: json['gift_id'] as int,
    giftName: json['gift_name'] as String,
    studentId: json['student_id'] as int,
    teacher: Ref.fromJson(json['teacher'] as Map<String, dynamic>),
    date: json['date'] as String,
  );
}
