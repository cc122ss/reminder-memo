class UserModel {
  final int? id;
  final String email;
  final String password;
  final String avatarPath;

  UserModel({
    this.id,
    required this.email,
    required this.password,
    this.avatarPath = '',
  });

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'email': email,
      'password': password,
      'avatar_path': avatarPath,
    };
    if (id != null) map['id'] = id;
    return map;
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'] as int?,
      email: map['email'] as String,
      password: map['password'] as String,
      avatarPath: (map['avatar_path'] as String?) ?? '',
    );
  }

  UserModel copyWith({String? email, String? password, String? avatarPath}) {
    return UserModel(
      id: id,
      email: email ?? this.email,
      password: password ?? this.password,
      avatarPath: avatarPath ?? this.avatarPath,
    );
  }
}
