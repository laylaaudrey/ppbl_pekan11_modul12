class User {
  final int id;
  final String name, email;
  const User({required this.id, required this.name, required this.email});
  factory User.fromJson(Map<String, dynamic> json) => User(
    id: int.parse(json['id'].toString()), name: json['name'].toString(),
    email: json['email'].toString());
  // Domain admin dibatasi di backend; otorisasi tetap dilakukan Laravel.
  bool get isAdmin => email.toLowerCase().endsWith('@mitigasi.plus');
}
