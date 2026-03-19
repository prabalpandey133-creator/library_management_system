class UserModel {
  final String uid;
  final String? name;
  final String email;
  final String? passwordHash;

  const UserModel({
    required this.uid,
    this.name,
    required this.email,
    this.passwordHash,
  });

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'passwordHash': passwordHash,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] as String? ?? '',
      name: map['name'] as String?,
      email: map['email'] as String? ?? '',
      passwordHash: map['passwordHash'] as String?,
    );
  }
}
