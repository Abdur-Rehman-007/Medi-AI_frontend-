class User {
  final String id;
  final String name;
  final String email;
  final String role; // Student, Doctor, Admin, Faculty
  final String? department;
  final bool emailVerified;
  final String? phone;
  final String? profileImage;
  final String? cmsId; // CMS ID for all users

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.department,
    required this.emailVerified,
    this.phone,
    this.profileImage,
    this.cmsId,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      role: json['role'] ?? 'Student',
      department: json['department'],
      emailVerified: json['emailVerified'] ?? false,
      phone: json['phone'],
      profileImage: json['profileImage'],
      cmsId: json['cmsId'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'role': role,
      'department': department,
      'emailVerified': emailVerified,
      'phone': phone,
      'profileImage': profileImage,
      'cmsId': cmsId,
    };
  }

  bool get isStudent => role.toLowerCase() == 'student';
  bool get isFaculty => role.toLowerCase() == 'faculty';
  bool get isDoctor => role.toLowerCase() == 'doctor';
  bool get isAdmin => role.toLowerCase() == 'admin';
  bool get isStudentOrFaculty => isStudent || isFaculty;
}
