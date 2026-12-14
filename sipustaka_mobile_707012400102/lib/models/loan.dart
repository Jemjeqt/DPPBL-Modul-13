import 'book.dart';

// ============================================================
// MODEL LOAN (PEMINJAMAN)
// ============================================================
// Contoh JSON dari API (tabel loans, beserta relasi book):
// {
//   "id": 1, "book_id": 3, "user_id": 2,
//   "tanggal_pinjam": "2026-11-14",
//   "tanggal_kembali": null,            <- boleh null
//   "status": "Dipinjam",
//   "book": { ...data buku... }
// }

class Loan {
  static const statusDipinjam = 'Dipinjam';
  static const statusDikembalikan = 'Dikembalikan';

  final int id;
  final int bookId;
  final int userId;
  final DateTime? tanggalPinjam;
  final DateTime? tanggalKembali;
  final String status;
  final Book? book;

  Loan({
    required this.id,
    required this.bookId,
    required this.userId,
    required this.status,
    this.tanggalPinjam,
    this.tanggalKembali,
    this.book,
  });

  factory Loan.fromJson(Map<String, dynamic> json) {
    return Loan(
      id: int.parse(json['id'].toString()),
      bookId: int.parse(json['book_id'].toString()),
      userId: int.parse(json['user_id'].toString()),
      tanggalPinjam: DateTime.tryParse(json['tanggal_pinjam'] ?? ''),
      tanggalKembali: DateTime.tryParse(json['tanggal_kembali'] ?? ''),
      status: json['status'] ?? statusDipinjam,
      book: json['book'] is Map<String, dynamic>
          ? Book.fromJson(json['book'])
          : null,
    );
  }

  factory Loan.fromMap(Map<String, dynamic> map, {Book? book}) => Loan(
    id: map['id'],
    bookId: map['book_id'],
    userId: map['user_id'],
    status: map['status'],
    tanggalPinjam: DateTime.tryParse(map['tanggal_pinjam'] ?? ''),
    tanggalKembali: DateTime.tryParse(map['tanggal_kembali'] ?? ''),
    book: book,
  );

  Map<String, Object?> toMap() => {
    'id': id,
    'book_id': bookId,
    'user_id': userId,
    'tanggal_pinjam': tanggalPinjam?.toIso8601String(),
    'tanggal_kembali': tanggalKembali?.toIso8601String(),
    'status': status,
  };

  bool get isReturned => status == statusDikembalikan;
}
