import '../utils/helpers.dart';

class Post {
  final int id;
  final int? userId; // pemilik artikel
  final String title;
  final String content;
  final String? fileName; // nama file lampiran
  final String? fileUrl; // alamat untuk membuka file lampiran
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Post({
    required this.id,
    required this.userId,
    required this.title,
    required this.content,
    this.fileName,
    this.fileUrl,
    this.createdAt,
    this.updatedAt,
  });

  factory Post.fromJson(Map<String, dynamic> json) {
    return Post(
      id: int.parse(json['id'].toString()),
      userId: int.tryParse(json['user_id'].toString()),
      title: json['title'] ?? '',
      content: json['content'] ?? '',
      fileName: json['file_name'],
      fileUrl: json['file_url'],
      // tryParse: kalau gagal hasilnya null (tidak error)
      createdAt: DateTime.tryParse(json['created_at'] ?? '')?.toLocal(),
      updatedAt: DateTime.tryParse(json['updated_at'] ?? '')?.toLocal(),
    );
  }

  /// Apakah artikel punya file lampiran?
  bool get hasFile => fileUrl != null;

  /// Apakah lampirannya berupa gambar?
  bool get hasImage => hasFile && isImageFile(fileName ?? '');

  /// URL gambar + versi, agar gambar lama tidak tertahan di cache
  /// setelah file diganti.
  String get imageUrl => '$fileUrl?v=${updatedAt?.millisecondsSinceEpoch}';

  // ----------------------------------------------------------
  // Untuk SQLite (tabel posts)
  // ----------------------------------------------------------

  /// Mengubah objek Post menjadi Map (satu baris tabel posts)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'title': title,
      'content': content,
      'file_name': fileName,
      'file_url': fileUrl,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'synced_at': DateTime.now().toIso8601String(), // waktu disimpan
    };
  }

  /// Mengubah baris tabel posts menjadi objek Post
  factory Post.fromMap(Map<String, dynamic> map) {
    return Post(
      id: map['id'] as int,
      userId: map['user_id'] as int?,
      title: map['title'] as String,
      content: map['content'] as String,
      fileName: map['file_name'] as String?,
      fileUrl: map['file_url'] as String?,
      createdAt: DateTime.tryParse(map['created_at'] ?? ''),
      updatedAt: DateTime.tryParse(map['updated_at'] ?? ''),
    );
  }
}
