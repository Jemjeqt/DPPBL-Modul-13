import '../models/book.dart';

class BookState {
  final List<Book> books;
  final bool isLoading; // sedang sinkronisasi dengan server
  final bool isSaving;
  final bool isOffline; // server tidak bisa dihubungi
  final DateTime? lastSync;
  final String? errorText; // error saat belum ada data sama sekali
  final String? message;
  final bool isError;

  const BookState({
    this.books = const [],
    this.isLoading = false,
    this.isSaving = false,
    this.isOffline = false,
    this.lastSync,
    this.errorText,
    this.message,
    this.isError = false,
  });

  /// message dan errorText hanya berlaku satu kali (tidak ikut disalin).
  BookState copyWith({
    List<Book>? books,
    bool? isLoading,
    bool? isSaving,
    bool? isOffline,
    DateTime? lastSync,
    String? errorText,
    String? message,
    bool isError = false,
  }) {
    return BookState(
      books: books ?? this.books,
      isLoading: isLoading ?? this.isLoading,
      isSaving: isSaving ?? this.isSaving,
      isOffline: isOffline ?? this.isOffline,
      lastSync: lastSync ?? this.lastSync,
      errorText: errorText,
      message: message,
      isError: isError,
    );
  }
}
