class AppUser {
  AppUser({
    required this.id,
    required this.role,
    this.firstName,
    this.lastName,
    this.email,
    this.username,
    this.department,
    this.designation,
  });

  final int id;
  final String role;
  final String? firstName;
  final String? lastName;
  final String? email;
  final String? username;
  final String? department;
  final String? designation;

  String get displayName {
    if (username != null && username!.isNotEmpty) return username!;
    return '${firstName ?? ''} ${lastName ?? ''}'.trim();
  }

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      id: json['id'] as int,
      role: json['role'] as String,
      firstName: json['first_name'] as String?,
      lastName: json['last_name'] as String?,
      email: json['email'] as String?,
      username: json['username'] as String?,
      department: json['department'] as String?,
      designation: json['designation'] as String?,
    );
  }
}
