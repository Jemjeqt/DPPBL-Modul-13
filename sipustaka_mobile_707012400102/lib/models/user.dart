// ============================================================
// MODEL USER
// ============================================================
// Model = "cetakan" data. JSON dari Laravel diubah menjadi objek Dart.
//
// Contoh JSON dari API:
// { "id": 1, "name": "Budi", "email": "budi@mail.com" }

class User {
  final int id;
  final String name;
  final String email;

  User({required this.id, required this.name, required this.email});

  factory User.fromMap(Map<String, dynamic> map) =>
      User(id: map['user_id'], name: map['name'], email: map['email']);

  Map<String, Object?> toMap() => {'user_id': id, 'name': name, 'email': email};

  // Mengubah Map (JSON) menjadi objek User
  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: int.parse(json['id'].toString()),
      name: json['name'] ?? '',
      email: json['email'] ?? '',
    );
  }
}
