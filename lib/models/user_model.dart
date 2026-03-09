class UserModel {
  final String id;
  final String username;
  final String? email;
  final String? name;

  UserModel({required this.id, required this.username, this.email, this.name});

  factory UserModel.fromJson(dynamic json) {
    if (json == null || json is! Map) {
      return UserModel(id: '', username: 'Utilisateur');
    }

    final map = Map<String, dynamic>.from(json);
    return UserModel(
      id: map['id']?.toString() ?? '',
      username: map['username'] as String? ?? map['email'] as String? ?? '',
      email: map['email'] as String?,
      name: map['name'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'username': username, 'email': email, 'name': name};
  }
}
