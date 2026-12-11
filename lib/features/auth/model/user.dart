/// `UserSerializer` from apps/users/serializers.py.
class User {
  const User({
    required this.id,
    required this.email,
    required this.firstName,
    required this.lastName,
    this.role = 'owner',
    this.preferredLanguage = 'en',
    this.timezone = 'UTC',
    this.dateJoined,
  });

  final int id;
  final String email;
  final String firstName;
  final String lastName;
  final String role;
  final String preferredLanguage;
  final String timezone;
  final DateTime? dateJoined;

  String get fullName {
    final name = '$firstName $lastName'.trim();
    return name.isEmpty ? email : name;
  }

  String get initials {
    final parts = [firstName, lastName].where((p) => p.isNotEmpty).map((p) => p[0]);
    final value = parts.join().toUpperCase();
    return value.isEmpty ? email.substring(0, 1).toUpperCase() : value;
  }

  factory User.fromJson(Map<String, dynamic> json) => User(
        id: (json['id'] as num).toInt(),
        email: json['email'] as String? ?? '',
        firstName: json['first_name'] as String? ?? '',
        lastName: json['last_name'] as String? ?? '',
        role: json['role'] as String? ?? 'owner',
        preferredLanguage: json['preferred_language'] as String? ?? 'en',
        timezone: json['timezone'] as String? ?? 'UTC',
        dateJoined: DateTime.tryParse(json['date_joined'] as String? ?? ''),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'email': email,
        'first_name': firstName,
        'last_name': lastName,
        'role': role,
        'preferred_language': preferredLanguage,
        'timezone': timezone,
        'date_joined': dateJoined?.toIso8601String(),
      };
}
