/// Small {id, name} object used for classroom, teacher, supervisor and curriculum references.
class Ref {
  const Ref({required this.id, required this.name});

  final int id;
  final String name;

  factory Ref.fromJson(Map<String, dynamic> json) =>
      Ref(id: json['id'] as int, name: json['name'] as String);

  static Ref? maybe(dynamic json) =>
      json is Map<String, dynamic> ? Ref.fromJson(json) : null;

  Map<String, dynamic> toJson() => {'id': id, 'name': name};
}
