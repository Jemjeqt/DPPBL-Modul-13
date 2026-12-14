import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../config/app_theme.dart';
import '../cubits/product_cubit.dart';
import '../cubits/connectivity_cubit.dart';
import '../cubits/theme_cubit.dart';
import '../utils/helpers.dart';

/// Status online/offline, waktu sinkron terakhir, tombol sinkron dan tema.
class SyncStatusBar extends StatelessWidget {
  const SyncStatusBar({super.key});

  @override
  Widget build(BuildContext context) {
    final isOnline = context.watch<ConnectivityCubit>().state;
    final products = context.watch<ProductCubit>().state;
    final isDark = context.watch<ThemeCubit>().state == ThemeMode.dark;
    final offline = !isOnline || products.isOffline;

    final text = products.isLoading
        ? 'Menyinkronkan...'
        : offline
        ? 'Offline, data ${formatWaktu(products.lastSync)}'
        : 'Online, sinkron ${formatWaktu(products.lastSync)}';

    return Row(
      children: [
        Icon(
          offline ? Icons.cloud_off_outlined : Icons.cloud_done_outlined,
          size: 18,
          color: offline ? context.merah : context.abu,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 12,
              color: offline ? context.merah : context.abu,
            ),
          ),
        ),
        IconButton(
          tooltip: 'Sinkronkan',
          icon: const Icon(Icons.sync),
          onPressed: () =>
              context.read<ProductCubit>().loadProducts(notify: true),
        ),
        IconButton(
          tooltip: isDark ? 'Mode terang' : 'Mode gelap',
          icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
          onPressed: () => context.read<ThemeCubit>().toggleTheme(),
        ),
      ],
    );
  }
}
