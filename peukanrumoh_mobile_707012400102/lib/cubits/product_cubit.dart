import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/product.dart';
import '../models/upload_file.dart';
import '../services/api_service.dart';
import 'product_state.dart';

// ============================================================
// PRODUCT CUBIT (CRUD PRODUK)
// ============================================================
// Pola setiap fungsi selalu sama:
//   1. emit state "loading"
//   2. panggil API (di dalam try)
//   3. berhasil -> emit state dengan data baru
//      gagal    -> emit state dengan pesan error (catch)

class ProductCubit extends Cubit<ProductState> {
  final ApiService api;

  ProductCubit(this.api) : super(const ProductState());

  static const offlineMessage =
      'Tidak ada koneksi. Perubahan hanya bisa dilakukan saat online.';

  /// Tampilkan cache SQLite lebih dulu, lalu sinkronkan dengan GET /products.
  Future<void> loadProducts({String search = '', bool notify = false}) async {
    if (state.products.isEmpty) {
      emit(
        state.copyWith(
          products: await api.db.getProducts(),
          lastSync: await api.db.getLastSync(),
        ),
      );
    }
    emit(state.copyWith(isLoading: true));
    try {
      final products = await api.getProducts(search: search);
      final now = DateTime.now();
      // Hasil pencarian hanya sebagian, jadi cache tidak diganti.
      if (search.isEmpty) {
        await api.db.replaceProducts(products);
        await api.db.saveLastSync(now);
      }
      emit(
        state.copyWith(
          products: products,
          isLoading: false,
          isOffline: false,
          lastSync: search.isEmpty ? now : null,
          message: notify ? 'Data berhasil disinkronkan' : null,
        ),
      );
    } on ApiException catch (e) {
      // Pencarian saat offline dilakukan pada data SQLite.
      final cached = await api.db.getProducts();
      emit(
        state.copyWith(
          products: cached
              .where((p) => p.name.toLowerCase().contains(search.toLowerCase()))
              .toList(),
          isLoading: false,
          isOffline: e.statusCode == 0,
          errorText: cached.isEmpty ? e.message : null,
        ),
      );
    }
  }

  Future<void> loadProductDetail(int id) async {
    try {
      final product = await api.getProduct(id);
      await api.db.saveProduct(product);
      emit(
        state.copyWith(products: _replaceProduct(product), isOffline: false),
      );
    } on ApiException catch (e) {
      if (e.statusCode == 0) {
        emit(state.copyWith(isOffline: true)); // pakai data dari cache
        return;
      }
      emit(state.copyWith(message: e.message, isError: true));
    }
  }

  Future<bool> createProduct(
    Map<String, String> fields, {
    UploadFile? image,
  }) async {
    emit(state.copyWith(isSaving: true));
    try {
      final created = await api.createProduct(fields, image: image);
      // Respons POST belum memuat data penjual, jadi ambil ulang produk lengkap
      final product = await api.getProduct(created.id);
      await api.db.saveProduct(product);
      emit(
        state.copyWith(
          products: [product, ...state.products],
          isSaving: false,
          message: 'Produk berhasil ditambahkan',
        ),
      );
      return true;
    } on ApiException catch (e) {
      return _fail(e);
    }
  }

  Future<bool> updateProduct(
    int id,
    Map<String, String> fields, {
    UploadFile? image,
    bool removeImage = false,
  }) async {
    emit(state.copyWith(isSaving: true));
    try {
      await api.updateProduct(
        id,
        fields,
        image: image,
        removeImage: removeImage,
      );
      final product = await api.getProduct(id);
      await api.db.saveProduct(product);
      emit(
        state.copyWith(
          products: _replaceProduct(product),
          isSaving: false,
          message: 'Produk berhasil diubah',
        ),
      );
      return true;
    } on ApiException catch (e) {
      return _fail(e);
    }
  }

  Future<bool> deleteProduct(int id) async {
    emit(state.copyWith(isSaving: true));
    try {
      await api.deleteProduct(id);
      await api.db.deleteProduct(id);
      emit(
        state.copyWith(
          products: state.products.where((p) => p.id != id).toList(),
          isSaving: false,
          message: 'Produk berhasil dihapus',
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

  /// Mengganti satu produk di dalam daftar dengan versi terbarunya.
  List<Product> _replaceProduct(Product newProduct) {
    return state.products
        .map((p) => p.id == newProduct.id ? newProduct : p)
        .toList();
  }
}
