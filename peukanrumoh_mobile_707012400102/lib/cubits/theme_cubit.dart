import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../services/local_db.dart';

class ThemeCubit extends Cubit<ThemeMode> {
  final LocalDb db;

  ThemeCubit(this.db, super.initialMode);

  static Future<ThemeMode> loadSavedTheme(LocalDb db) async {
    final value = await db.getSetting('theme_mode');
    return value == 'dark' ? ThemeMode.dark : ThemeMode.light;
  }

  Future<void> toggleTheme() async {
    final mode = state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    emit(mode);
    await db.saveSetting('theme_mode', mode.name);
  }
}
