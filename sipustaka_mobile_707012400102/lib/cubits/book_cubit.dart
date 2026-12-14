import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/book.dart';
import '../models/upload_file.dart';
import '../services/api_service.dart';
import 'book_state.dart';

// ============================================================
// BOOK CUBIT (CRUD BUKU)
// ============================================================
// Pola setiap fungsi selalu sama:
//   1. emit state "loading"
//   2. panggil API (di dalam try)
//   3. berhasil -> emit state dengan data baru
//      gagal    -> emit state dengan pesan error (catch)

class BookCubit extends Cubit<BookState> {
  final ApiService api;

  BookCubit(this.api) : super(const BookState());

  static const offlineMessage =
      'Tidak ada koneksi. Perubahan hanya bisa dilakukan saat online.';

  /// Tampilkan cache SQLite lebih dulu, lalu sinkronkan dengan GET /books.
  Future<void> loadBooks({bool notify = false}) async {
    if (state.isLoading) return;
    if (state.books.isEmpty) {
      emit(
        state.copyWith(
          books: await api.db.getBooks(),
          lastSync: await api.db.getLastSync(),
        ),
      );
    }
    emit(state.copyWith(isLoading: true));
    try {
      final books = await api.getBooks();
      final now = DateTime.now();
      await api.db.replaceBooks(books);
      await api.db.saveLastSync(now);
      emit(
        state.copyWith(
          books: books,
          isLoading: false,
          isOffline: false,
          lastSync: now,
          message: notify ? 'Data berhasil disinkronkan' : null,
        ),
      );
    } on ApiException catch (e) {
      emit(
        state.copyWith(
          isLoading: false,
          isOffline: e.statusCode == 0,
          errorText: state.books.isEmpty ? e.message : null,
        ),
      );
    }
  }

  Future<void> loadBookDetail(int id) async {
    try {
      final book = await api.getBook(id);
      await api.db.saveBook(book);
      emit(state.copyWith(books: _replaceBook(book), isOffline: false));
    } on ApiException catch (e) {
      if (e.statusCode == 0) {
        emit(state.copyWith(isOffline: true)); // pakai data dari cache
        return;
      }
      emit(state.copyWith(message: e.message, isError: true));
    }
  }

  Future<bool> createBook(
    Map<String, String> fields, {
    UploadFile? cover,
  }) async {
    emit(state.copyWith(isSaving: true));
    try {
      final book = await api.createBook(fields, cover: cover);
      await api.db.saveBook(book);
      emit(
        state.copyWith(
          books: [book, ...state.books],
          isSaving: false,
          message: 'Buku berhasil ditambahkan',
        ),
      );
      return true;
    } on ApiException catch (e) {
      return _fail(e);
    }
  }

  Future<bool> updateBook(
    int id,
    Map<String, String> fields, {
    UploadFile? cover,
    bool removeCover = false,
  }) async {
    emit(state.copyWith(isSaving: true));
    try {
      final book = await api.updateBook(
        id,
        fields,
        cover: cover,
        removeCover: removeCover,
      );
      await api.db.saveBook(book);
      emit(
        state.copyWith(
          books: _replaceBook(book),
          isSaving: false,
          message: 'Buku berhasil diubah',
        ),
      );
      return true;
    } on ApiException catch (e) {
      return _fail(e);
    }
  }

  Future<bool> deleteBook(int id) async {
    emit(state.copyWith(isSaving: true));
    try {
      await api.deleteBook(id);
      await api.db.deleteBook(id);
      emit(
        state.copyWith(
          books: state.books.where((b) => b.id != id).toList(),
          isSaving: false,
          message: 'Buku berhasil dihapus',
        ),
      );
      return true;
    } on ApiException catch (e) {
      return _fail(e);
    }
  }

  bool _fail(ApiException e) {
    emit(
      state.copyWith(
        isSaving: false,
        isOffline: e.statusCode == 0 ? true : null,
        message: e.statusCode == 0 ? offlineMessage : e.message,
        isError: true,
      ),
    );
    return false;
  }

  /// Mengganti satu buku di dalam daftar dengan versi terbarunya.
  List<Book> _replaceBook(Book newBook) {
    return state.books.map((b) => b.id == newBook.id ? newBook : b).toList();
  }
}
