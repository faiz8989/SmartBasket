import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../services/persistence_service.dart';

class ThemeModeNotifier extends StateNotifier<ThemeMode> {
  ThemeModeNotifier()
      : super(PersistenceService.isDarkMode ? ThemeMode.dark : ThemeMode.light);

  void toggle() {
    final isDark = state == ThemeMode.dark;
    state = isDark ? ThemeMode.light : ThemeMode.dark;
    PersistenceService.setDarkMode(!isDark);
  }

  void setDark() {
    state = ThemeMode.dark;
    PersistenceService.setDarkMode(true);
  }

  void setLight() {
    state = ThemeMode.light;
    PersistenceService.setDarkMode(false);
  }
}

final themeModeProvider = StateNotifierProvider<ThemeModeNotifier, ThemeMode>((ref) {
  return ThemeModeNotifier();
});
