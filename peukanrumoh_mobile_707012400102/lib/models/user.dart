// Contoh JSON dari API:
// { "id": 1, "name": "Budi", "email": "budi@mail.com", "role": "pedagang" }

class User {
  final int id;
  final String name;
  final String email;
  final String role;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
  });

  factory User.fromMap(Map<String, dynamic> map) => User(
    id: map['user_id'],
    name: map['name'],
    email: map['email'],
    role: map['role'],
  );

  Map<String, Object?> toMap() => {
    'user_id': id,
    'name': name,
    'email': email,
    'role': role,
  };

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: int.parse(json['id'].toString()),
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      role: json['role'] ?? 'pembeli',
    );
  }
}
