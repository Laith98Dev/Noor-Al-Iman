class MemorizationRecord {
  const MemorizationRecord({
    required this.id,
    required this.studentId,
    required this.surahName,
    required this.fromVerse,
    required this.toVerse,
    required this.versesCount,
    required this.date,
    this.evaluation,
    this.notes,
  });

  final int id;
  final int studentId;
  final String surahName;
  final int fromVerse;
  final int toVerse;
  final int versesCount;
  final String? evaluation;
  final String? notes;
  final String date;

  factory MemorizationRecord.fromJson(Map<String, dynamic> json) =>
      MemorizationRecord(
        id: json['m_id'] as int,
        studentId: json['student_id'] as int,
        surahName: json['surah_name'] as String,
        fromVerse: json['from_verse'] as int,
        toVerse: json['to_verse'] as int,
        versesCount: json['verses_count'] as int,
        evaluation: json['evaluation'] as String?,
        notes: json['notes'] as String?,
        date: json['date'] as String,
      );
}

class MemorizationInput {
  const MemorizationInput({
    required this.surahName,
    required this.fromVerse,
    required this.toVerse,
    required this.date,
    this.evaluation,
    this.notes,
  });

  final String surahName;
  final int fromVerse;
  final int toVerse;
  final String date;
  final String? evaluation;
  final String? notes;

  Map<String, dynamic> toJson() => {
    'surah_name': surahName,
    'from_verse': fromVerse,
    'to_verse': toVerse,
    'date': date,
    'evaluation': evaluation,
    'notes': notes,
  };
}
