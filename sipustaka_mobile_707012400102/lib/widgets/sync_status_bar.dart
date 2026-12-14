import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../config/app_theme.dart';
import '../cubits/book_cubit.dart';
import '../cubits/connectivity_cubit.dart';
import '../cubits/theme_cubit.dart';
import '../utils/helpers.dart';

/// Status online/offline, waktu sinkron terakhir, tombol sinkron dan tema.
class SyncStatusBar extends StatelessWidget {
  const SyncStatusBar({super.key});

  @override
  Widget build(BuildContext context) {
    final isOnline = context.watch<ConnectivityCubit>().state;
    final books = context.watch<BookCubit>().state;
    final isDark = context.watch<ThemeCubit>().state == ThemeMode.dark;
    final offline = !isOnline || books.isOffline;

    final text = books.isLoading
        ? 'Menyinkronkan...'
        : offline
        ? 'Offline, data ${formatWaktu(books.lastSync)}'
        : 'Online, sinkron ${formatWaktu(books.lastSync)}';

    return Row(
      children: [
        Icon(
          offline ? Icons.cloud_off_outlined : Icons.cloud_done_outlined,
          size: 18,
          color: offline ? context.danger : context.textGrey,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontFamily: AppFonts.mono,
              fontSize: 12,
              color: offline ? context.danger : context.textGrey,
            ),
          ),
        ),
        IconButton(
          tooltip: 'Sinkronkan',
          icon: const Icon(Icons.sync),
          onPressed: () => context.read<BookCubit>().loadBooks(notify: true),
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
