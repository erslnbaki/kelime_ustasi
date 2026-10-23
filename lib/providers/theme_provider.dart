import 'package:flutter/material.dart';
import '../models/game_theme.dart';

/// UserProvider'dan tema bilgisini alıp Flutter ThemeData'ya dönüştüren provider
class AppThemeProvider with ChangeNotifier {
  GameTheme _currentTheme = GameTheme.getById('default')!;

  GameTheme get currentTheme => _currentTheme;
  ThemeColors get colors => _currentTheme.colors;

  void updateTheme(String themeId) {
    final theme = GameTheme.getById(themeId);
    if (theme != null) {
      _currentTheme = theme;
      notifyListeners();
    }
  }

  /// UserProvider ile senkronize et - sadece farklıysa güncelle (titreme önleme)
  void syncWithUserTheme(String themeId) {
    if (_currentTheme.id != themeId) {
      final theme = GameTheme.getById(themeId);
      if (theme != null) {
        _currentTheme = theme;
        // ProxyProvider update'den sonra bir kez notify et
        Future.microtask(() => notifyListeners());
      }
    }
  }

  ThemeData getThemeData() {
    return ThemeData(
      useMaterial3: true,
      brightness: _isDark ? Brightness.dark : Brightness.light,

      colorScheme: ColorScheme(
        brightness: _isDark ? Brightness.dark : Brightness.light,
        primary: colors.primaryColor,
        onPrimary: Colors.white,
        secondary: colors.secondaryColor,
        onSecondary: Colors.white,
        error: Colors.red,
        onError: Colors.white,
        surface: colors.surfaceColor,
        onSurface: colors.textColor,
      ),

      scaffoldBackgroundColor: colors.backgroundColor,

      appBarTheme: AppBarTheme(
        backgroundColor: colors.primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),

      cardTheme: CardThemeData(
        color: colors.surfaceColor,
        elevation: 2,
      ),

      fontFamily: 'Poppins',
      textTheme: TextTheme(
        bodyLarge: TextStyle(color: colors.textColor, fontFamily: 'Poppins'),
        bodyMedium: TextStyle(color: colors.textColor, fontFamily: 'Poppins'),
        bodySmall: TextStyle(color: colors.textSecondaryColor, fontFamily: 'Poppins'),
        titleLarge: TextStyle(color: colors.textColor, fontFamily: 'Poppins'),
        titleMedium: TextStyle(color: colors.textColor, fontFamily: 'Poppins'),
        titleSmall: TextStyle(color: colors.textColor, fontFamily: 'Poppins'),
      ),
    );
  }

  bool get _isDark {
    // Arka plan renginin parlaklığına göre dark mode'u belirle
    final luminance = colors.backgroundColor.computeLuminance();
    return luminance < 0.5;
  }
}
