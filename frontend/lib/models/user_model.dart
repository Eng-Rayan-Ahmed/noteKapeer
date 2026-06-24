class User {
  String? id;
  String name;
  String email;
  String? token;

  User({
    this.id,
    required this.name,
    required this.email,
    this.token,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? json['_id'],
      name: json['name'],
      email: json['email'],
      token: json['token'],
    );
  }
}