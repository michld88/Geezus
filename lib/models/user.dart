/// Model data user aplikasi.
/// Modul III: model/class dengan fromJson & toJson.
class User {
  final String username;
  final String name;
  final String email;
  final int avatarId;

  const User({
    required this.username,
    required this.name,
    required this.email,
    this.avatarId = 0,
  });

  factory User.fromJson(Map<String, dynamic> json) => User(
        username: json['username'] as String? ?? '',
        name: json['name'] as String? ?? '',
        email: json['email'] as String? ?? '',
        avatarId: json['avatar_id'] as int? ?? 0,
      );

  Map<String, dynamic> toJson() => {
        'username': username,
        'name': name,
        'email': email,
        'avatar_id': avatarId,
      };
}
