class User {
  final int? id;
  final String username;
  final String? token;

  User({this.id, required this.username, this.token});

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['userId'] ?? json['id'],
      username: json['username'] ?? '',
      token: json['token'],
    );
  }
}
