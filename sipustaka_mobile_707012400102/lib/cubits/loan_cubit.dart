import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/loan.dart';
import '../services/api_service.dart';
import '../utils/helpers.dart';
import 'book_cubit.dart';
import 'loan_state.dart';

// ============================================================
// LOAN CUBIT (PEMINJAMAN)
// ============================================================
// Pola setiap fungsi: loading -> try (panggil API) -> emit data / emit error.
// Pesan error dari Laravel (misalnya 403 atau 422) tampil di SnackBar.

class LoanCubit extends Cubit<LoanState> {
  final ApiService api;

  LoanCubit(this.api) : super(const LoanState());

  /// READ: ambil peminjaman milik user yang login (GET /loans)
  Future<void> loadLoans() async {
    final cached = state.loans.isEmpty ? await api.db.getLoans() : state.loans;
    emit(LoanState(loans: cached, isLoading: true));
    try {
      final loans = await api.getLoans();
      await api.db.replaceLoans(loans);
      emit(LoanState(loans: loans));
    } on ApiException catch (e) {
      emit(LoanState(loans: state.loans, errorText: e.message));
    }
  }

  /// CREATE: pinjam buku (POST /loans). Mengembalikan true jika berhasil.
  Future<bool> borrowBook(int bookId) async {
    emit(LoanState(loans: state.loans, isSaving: true));
    try {
      final loan = await api.createLoan(
        bookId,
        formatTanggalApi(DateTime.now()),
      );
      emit(
        LoanState(
          loans: [loan, ...state.loans],
          message: 'Buku berhasil dipinjam',
        ),
      );
      await api.db.replaceLoans(state.loans);
      return true;
    } on ApiException catch (e) {
      emit(
        LoanState(
          loans: state.loans,
          message: e.statusCode == 0 ? BookCubit.offlineMessage : e.message,
          isError: true,
        ),
      );
      return false;
    }
  }

  /// UPDATE: ubah status menjadi "Dikembalikan" (PATCH /loans/{id})
  Future<bool> returnLoan(int id) async {
    emit(LoanState(loans: state.loans, isSaving: true));
    try {
      final updated = await api.updateLoanStatus(id, Loan.statusDikembalikan);
      emit(
        LoanState(
          loans: state.loans.map((l) => l.id == id ? updated : l).toList(),
          message: 'Buku berhasil dikembalikan',
        ),
      );
      await api.db.replaceLoans(state.loans);
      return true;
    } on ApiException catch (e) {
      emit(
        LoanState(
          loans: state.loans,
          message: e.statusCode == 0 ? BookCubit.offlineMessage : e.message,
          isError: true,
        ),
      );
      return false;
    }
  }

  /// DELETE: hapus peminjaman sendiri (DELETE /loans/{id})
  Future<bool> deleteLoan(int id) async {
    emit(LoanState(loans: state.loans, isSaving: true));
    try {
      await api.deleteLoan(id);
      emit(
        LoanState(
          loans: state.loans.where((l) => l.id != id).toList(),
          message: 'Peminjaman berhasil dihapus',
        ),
      );
      await api.db.replaceLoans(state.loans);
      return true;
    } on ApiException catch (e) {
      emit(
        LoanState(
          loans: state.loans,
          message: e.statusCode == 0 ? BookCubit.offlineMessage : e.message,
          isError: true,
        ),
      );
      return false;
    }
  }

  /// Dipanggil saat logout agar peminjaman user lama tidak terlihat.
  void reset() => emit(const LoanState());
}
