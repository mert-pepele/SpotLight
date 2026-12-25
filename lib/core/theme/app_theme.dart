import 'package:flutter/material.dart';

/// Uygulama teması. Bkz. docs/05-ui-ux-guidelines.md
class AppTheme {
  AppTheme._();

  static const seedColor = Color(0xFFE0A100);

  /// Ayarlar ekranındaki koyu tema seçimi bu değeri değiştirir.
  static final ValueNotifier<ThemeMode> mode =
      ValueNotifier<ThemeMode>(ThemeMode.light);

  static ThemeData light() {
    return ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: seedColor));
  }

  static ThemeData dark() {
    return ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: seedColor,
        brightness: Brightness.dark,
      ),
    );
  }

  static void applyUserPreference(bool darkMode) {
    mode.value = darkMode ? ThemeMode.dark : ThemeMode.light;
  }
}