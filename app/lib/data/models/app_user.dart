enum UserRole {
  admin,
  teacher,
  supervisor;

  static UserRole fromString(String value) =>
      UserRole.values.firstWhere((r) => r.name == value);

  String get homePath => '/$name';
}

class AppUser {
  const AppUser({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.role,
  });

  final int id;
  final String firstName;
  final String lastName;
  final String? email;
  final UserRole role;

  String get fullName => '$firstName $lastName';

  String get initials =>
      '${firstName.isNotEmpty ? firstName[0] : ''}${lastName.isNotEmpty ? lastName[0] : ''}'
          .toUpperCase();

  factory AppUser.fromJson(Map<String, dynamic> json) => AppUser(
    id: json['id'] as int,
    firstName: json['first_name'] as String,
    lastName: json['last_name'] as String,
    email: json['email'] as String?,
    role: UserRole.fromString(json['role'] as String),
  );
}
