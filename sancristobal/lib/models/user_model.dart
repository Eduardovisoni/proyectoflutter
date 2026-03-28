class UserModel {
  final String uid;
  final String email;
  final String role; // 'master', 'user1', 'user2', 'user3'

  UserModel({
    required this.uid,
    required this.email,
    required this.role,
  });

  factory UserModel.fromMap(Map<String, dynamic> data, String uid) {
    return UserModel(
      uid: uid,
      email: data['email'] ?? '',
      role: data['role'] ?? 'user1',
    );
  }
}
