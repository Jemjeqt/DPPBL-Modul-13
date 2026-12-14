// Contoh JSON dari API:
// { "id": 1, "user_id": 2, "product_id": 5, "rating": 4, "comment": "Segar",
//   "created_at": "...", "user": {"id": 2, "name": "Budi"},
//   "product": {"id": 5, "name": "Wortel"} }

class Review {
  final int id;
  final int userId;
  final int productId;
  final int rating;
  final String? comment;
  final String userName;
  final String productName;
  final DateTime? createdAt;

  Review({
    required this.id,
    required this.userId,
    required this.productId,
    required this.rating,
    required this.userName,
    required this.productName,
    this.comment,
    this.createdAt,
  });

  factory Review.fromMap(Map<String, dynamic> map) => Review(
    id: map['id'],
    userId: map['user_id'],
    productId: map['product_id'],
    rating: map['rating'],
    comment: map['comment'],
    userName: map['user_name'],
    productName: map['product_name'],
    createdAt: DateTime.tryParse(map['created_at'] ?? ''),
  );

  Map<String, Object?> toMap() => {
    'id': id,
    'user_id': userId,
    'product_id': productId,
    'rating': rating,
    'comment': comment,
    'user_name': userName,
    'product_name': productName,
    'created_at': createdAt?.toIso8601String(),
  };

  factory Review.fromJson(Map<String, dynamic> json) {
    final user = json['user'];
    final product = json['product'];
    return Review(
      id: int.parse(json['id'].toString()),
      userId: int.parse(json['user_id'].toString()),
      productId: int.parse(json['product_id'].toString()),
      rating: int.parse(json['rating'].toString()),
      comment: json['comment'],
      userName: user is Map ? (user['name'] ?? '') : '',
      productName: product is Map ? (product['name'] ?? '') : '',
      createdAt: DateTime.tryParse(json['created_at'] ?? '')?.toLocal(),
    );
  }
}
