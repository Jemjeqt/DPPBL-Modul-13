import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../config/app_theme.dart';
import '../cubits/auth_cubit.dart';
import '../cubits/auth_state.dart';
import '../cubits/product_cubit.dart';
import '../cubits/product_state.dart';
import '../models/product.dart';
import '../models/user.dart';
import '../utils/helpers.dart';
import '../widgets/info_view.dart';
import '../widgets/panel_lengkung.dart';
import '../widgets/product_photo.dart';
import '../widgets/sync_status_bar.dart';
import 'login_page.dart';
import 'product_detail_page.dart';
import 'product_form_page.dart';
import 'reviews_page.dart';

// ============================================================
// HALAMAN UTAMA: DAFTAR PRODUK  (GET /api/peukanrumoh/products)
// ============================================================

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _search() {
    context.read<ProductCubit>().loadProducts(
      search: _searchController.text.trim(),
    );
  }

  void _openLogin() {
    Navigator.push(context, MaterialPageRoute(builder: (_) => LoginPage()));
  }

  void _openAddProduct() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ProductFormPage()),
    );
  }

  void _showProfile(User user) {
    showModalBottomSheet(
      context: context,
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.fromLTRB(24, 0, 24, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                user.name,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: context.tinta,
                ),
              ),
              SizedBox(height: 2),
              Text(
                '${user.email}  |  ${user.role}',
                style: TextStyle(color: context.abu),
              ),
              SizedBox(height: 24),
              OutlinedButton(
                onPressed: () {
                  Navigator.pop(sheetContext);
                  context.read<AuthCubit>().logout();
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: context.merah,
                  side: BorderSide(color: context.merah, width: 1.5),
                ),
                child: Text('Keluar dari akun'),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocBuilder<AuthCubit, AuthState>(
        builder: (context, authState) {
          return BlocBuilder<ProductCubit, ProductState>(
            builder: (context, productState) {
              return RefreshIndicator(
                onRefresh: () => context.read<ProductCubit>().loadProducts(
                  search: _searchController.text.trim(),
                ),
                child: CustomScrollView(
                  physics: AlwaysScrollableScrollPhysics(),
                  slivers: [
                    SliverToBoxAdapter(child: _buildPanel(authState)),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(24, 8, 8, 0),
                        child: SyncStatusBar(),
                      ),
                    ),
                    SliverToBoxAdapter(child: _buildToolbar(productState, authState.isLoggedIn)),
                    ..._buildBody(productState),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildPanel(AuthState authState) {
    final user = authState.user;

    return PanelLengkung(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Peukan Rumoh',
                  style: TextStyle(
                    color: AppColors.kunyit,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              TextButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => ReviewsPage()),
                ),
                style: TextButton.styleFrom(foregroundColor: Colors.white),
                child: Text('Ulasan'),
              ),
              if (user != null)
                TextButton(
                  onPressed: () => _showProfile(user),
                  style: TextButton.styleFrom(foregroundColor: Colors.white),
                  child: Text('Akun'),
                )
              else if (!authState.isChecking)
                TextButton(
                  onPressed: _openLogin,
                  style: TextButton.styleFrom(foregroundColor: Colors.white),
                  child: Text('Masuk'),
                ),
            ],
          ),
          SizedBox(height: 16),
          Text(
            'Produk pasar',
            style: TextStyle(
              color: Colors.white,
              fontSize: 36,
              fontWeight: FontWeight.w800,
              height: 1.1,
            ),
          ),
          SizedBox(height: 18),
          TextField(
            controller: _searchController,
            textInputAction: TextInputAction.search,
            onSubmitted: (_) => _search(),
            decoration: InputDecoration(
              hintText: 'Cari nama produk',
              prefixIcon: Icon(Icons.search),
              suffixIcon: IconButton(
                tooltip: 'Cari',
                icon: Icon(Icons.arrow_forward),
                onPressed: _search,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(28),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(28),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(28),
                borderSide: BorderSide(color: AppColors.kunyit, width: 2),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildToolbar(ProductState state, bool isLoggedIn) {
    return Padding(
      padding: EdgeInsets.fromLTRB(24, 16, 16, 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              '${state.products.length} produk',
              style: TextStyle(color: context.abu, fontWeight: FontWeight.w600),
            ),
          ),
          if (isLoggedIn)
            TextButton.icon(
              onPressed: _openAddProduct,
              icon: Icon(Icons.add_rounded),
              label: Text('Tambah produk'),
            ),
        ],
      ),
    );
  }

  List<Widget> _buildBody(ProductState state) {
    final productCubit = context.read<ProductCubit>();

    if (state.isLoading && state.products.isEmpty) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(child: CircularProgressIndicator()),
        ),
      ];
    }

    if (state.errorText != null && state.products.isEmpty) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: InfoView(
            icon: Icons.cloud_off_rounded,
            title: 'Gagal terhubung ke server',
            subtitle: state.errorText!,
            buttonText: 'Coba lagi',
            onPressed: productCubit.loadProducts,
          ),
        ),
      ];
    }

    if (state.products.isEmpty) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: InfoView(
            icon: Icons.storefront_outlined,
            title: 'Produk tidak ditemukan',
            subtitle: 'Coba kata kunci lain atau tambahkan produk baru.',
          ),
        ),
      ];
    }

    return [
      SliverPadding(
        padding: EdgeInsets.fromLTRB(16, 4, 16, 32),
        sliver: SliverList.builder(
          itemCount: state.products.length,
          itemBuilder: (context, index) =>
              _ProductRow(product: state.products[index]),
        ),
      ),
    ];
  }
}

class _ProductRow extends StatelessWidget {
  final Product product;

  const _ProductRow({required this.product});

  @override
  Widget build(BuildContext context) {
    final habis = product.stock == 0;

    return InkWell(
      borderRadius: BorderRadius.circular(32),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ProductDetailPage(productId: product.id),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        child: Row(
          children: [
            ProductPhoto(product: product, size: 84),
            SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: context.tinta,
                      height: 1.2,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    product.storeName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: context.abu, fontSize: 13),
                  ),
                  SizedBox(height: 6),
                  Row(
                    children: [
                      Text(
                        formatRupiah(product.price),
                        style: TextStyle(
                          color: context.hijau,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      SizedBox(width: 12),
                      Text(
                        habis ? 'stok habis' : 'stok ${product.stock}',
                        style: TextStyle(
                          fontSize: 13,
                          color: habis ? context.merah : context.abu,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
