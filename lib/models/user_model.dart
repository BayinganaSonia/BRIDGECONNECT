class UserModel {
  final String uid;
  final String name;
  final String email;
  final String role;
  final List<String> skills;
  final String photo;
  final DateTime createdAt;
  final String bio;
  final String companyName;
  final bool isOnboarded;

  UserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.role,
    required this.skills,
    required this.photo,
    required this.createdAt,
    required this.bio,
    required this.companyName,
    required this.isOnboarded,
  });

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'role': role,
      'skills': skills,
      'photo': photo,
      'bio': bio,
      'companyName': companyName,
      'isOnboarded': isOnboarded,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      role: map['role'] ?? '',
      skills: List<String>.from(map['skills'] ?? []),
      photo: map['photo'] ?? '',
      bio: map['bio'] ?? '',
      companyName: map['companyName'] ?? '',
      isOnboarded: map['isOnboarded'] ?? false,
      createdAt:
          DateTime.tryParse(map['createdAt']?.toString() ?? '') ??
          DateTime.now(),
    );
  }
}
