import 'package:flutter/material.dart';

enum ThemeCategory {
  free,
  gold,
  gem,
  vip,
}

class GameTheme {
  final String id;
  final String name;
  final String icon;
  final int goldCost;
  final int gemCost;
  final bool isFree;
  final bool isVipOnly;
  final ThemeCategory category;
  final String? description;
  final ThemeColors colors;

  GameTheme({
    required this.id,
    required this.name,
    required this.icon,
    this.goldCost = 0,
    this.gemCost = 0,
    this.isFree = false,
    this.isVipOnly = false,
    required this.category,
    this.description,
    required this.colors,
  });

  static List<GameTheme> getAllThemes() {
    return [
      // ========== UCRETSIZ (2) ==========
      GameTheme(
        id: 'default',
        name: 'Varsayilan',
        icon: '☀️',
        isFree: true,
        category: ThemeCategory.free,
        description: 'Acik ve temiz',
        colors: ThemeColors.light(),
      ),
      GameTheme(
        id: 'gece',
        name: 'Gece Modu',
        icon: '🌙',
        isFree: true,
        category: ThemeCategory.free,
        description: 'Temel karanlik tema',
        colors: ThemeColors.gece(),
      ),

      // ========== ALTIN (4) ==========
      GameTheme(
        id: 'okyanus',
        name: 'Okyanus',
        icon: '🌊',
        goldCost: 500,
        category: ThemeCategory.gold,
        description: 'Derin mavi sakinlik',
        colors: ThemeColors.okyanus(),
      ),
      GameTheme(
        id: 'orman',
        name: 'Orman',
        icon: '🌲',
        goldCost: 600,
        category: ThemeCategory.gold,
        description: 'Dogal yesil huzur',
        colors: ThemeColors.orman(),
      ),
      GameTheme(
        id: 'gun_batimi',
        name: 'Gun Batimi',
        icon: '🌅',
        goldCost: 800,
        category: ThemeCategory.gold,
        description: 'Sicak turuncu tonlar',
        colors: ThemeColors.gunBatimi(),
      ),
      GameTheme(
        id: 'kiraz',
        name: 'Kiraz Cicegi',
        icon: '🌸',
        goldCost: 1000,
        category: ThemeCategory.gold,
        description: 'Zarif pembe Japon esintisi',
        colors: ThemeColors.kiraz(),
      ),

      // ========== ELMAS (5) ==========
      GameTheme(
        id: 'obsidian',
        name: 'Obsidyen',
        icon: '🖤',
        gemCost: 30,
        category: ThemeCategory.gem,
        description: 'Siyah + altin zarif vurgu',
        colors: ThemeColors.obsidian(),
      ),
      GameTheme(
        id: 'kutup',
        name: 'Kutup',
        icon: '❄️',
        gemCost: 50,
        category: ThemeCategory.gem,
        description: 'Buzul mavisi cam hissi',
        colors: ThemeColors.kutup(),
      ),
      GameTheme(
        id: 'neon',
        name: 'Neon Siber',
        icon: '⚡',
        gemCost: 80,
        category: ThemeCategory.gem,
        description: 'Gelecekten gelen neon isiklar',
        colors: ThemeColors.neon(),
      ),
      GameTheme(
        id: 'ametist',
        name: 'Ametist',
        icon: '🔮',
        gemCost: 100,
        category: ThemeCategory.gem,
        description: 'Mistik mor derinlik',
        colors: ThemeColors.ametist(),
      ),
      GameTheme(
        id: 'galaksi',
        name: 'Galaksi',
        icon: '🌌',
        gemCost: 150,
        category: ThemeCategory.gem,
        description: 'Sonsuz uzayin karanligi',
        colors: ThemeColors.galaksi(),
      ),

      // ========== VIP (1) ==========
      GameTheme(
        id: 'vip_theme',
        name: 'VIP Elite',
        icon: '👑',
        isVipOnly: true,
        category: ThemeCategory.vip,
        description: 'Siyah + altin premium',
        colors: ThemeColors.vipElite(),
      ),
    ];
  }

  static GameTheme? getById(String id) {
    try {
      return getAllThemes().firstWhere((theme) => theme.id == id);
    } catch (e) {
      return null;
    }
  }

  static List<GameTheme> getByCategory(ThemeCategory category) {
    return getAllThemes().where((theme) => theme.category == category).toList();
  }

  static List<GameTheme> getFreeThemes() {
    return getAllThemes().where((theme) => theme.isFree).toList();
  }

  static List<GameTheme> getGoldThemes() {
    return getAllThemes().where((theme) => theme.goldCost > 0).toList();
  }

  static List<GameTheme> getGemThemes() {
    return getAllThemes()
        .where((theme) => theme.gemCost > 0 && !theme.isVipOnly)
        .toList();
  }

  static List<GameTheme> getVipThemes() {
    return getAllThemes().where((theme) => theme.isVipOnly).toList();
  }
}

/// Tema renk tanimlamasi
class ThemeColors {
  final Color backgroundColor;
  final Color surfaceColor;
  final Color primaryColor;
  final Color secondaryColor;
  final Color tileBorderColor;
  final Color tileEmptyColor;
  final Color tileFilledColor;
  final Color textColor;
  final Color textSecondaryColor;

  ThemeColors({
    required this.backgroundColor,
    required this.surfaceColor,
    required this.primaryColor,
    required this.secondaryColor,
    required this.tileBorderColor,
    required this.tileEmptyColor,
    required this.tileFilledColor,
    required this.textColor,
    required this.textSecondaryColor,
  });

  // ===== UCRETSIZ =====

  // Varsayilan - Yumusak beyaz
  factory ThemeColors.light() {
    return ThemeColors(
      backgroundColor: const Color(0xFFFAFAFA),
      surfaceColor: const Color(0xFFFFFFFF),
      primaryColor: const Color(0xFF5B6EE1),
      secondaryColor: const Color(0xFF7C8BF0),
      tileBorderColor: const Color(0xFFE0E0E0),
      tileEmptyColor: const Color(0xFFFFFFFF),
      tileFilledColor: const Color(0xFFF5F5F5),
      textColor: const Color(0xFF37474F),
      textSecondaryColor: const Color(0xFF78909C),
    );
  }

  // Gece Modu - Temel karanlik
  factory ThemeColors.gece() {
    return ThemeColors(
      backgroundColor: const Color(0xFF1A1D2E),
      surfaceColor: const Color(0xFF242838),
      primaryColor: const Color(0xFF7B8CDE),
      secondaryColor: const Color(0xFF9BA5E8),
      tileBorderColor: const Color(0xFF3D4260),
      tileEmptyColor: const Color(0xFF2A2F42),
      tileFilledColor: const Color(0xFF353B52),
      textColor: const Color(0xFFE8EAF6),
      textSecondaryColor: const Color(0xFFA5ABD1),
    );
  }

  // ===== ALTIN =====

  // Okyanus - Derin mavi sakinlik
  factory ThemeColors.okyanus() {
    return ThemeColors(
      backgroundColor: const Color(0xFF0F1A2E),
      surfaceColor: const Color(0xFF162240),
      primaryColor: const Color(0xFF4DA8DA),
      secondaryColor: const Color(0xFF70C1E8),
      tileBorderColor: const Color(0xFF2A3F5F),
      tileEmptyColor: const Color(0xFF162240),
      tileFilledColor: const Color(0xFF1D2D50),
      textColor: const Color(0xFFD6EAF8),
      textSecondaryColor: const Color(0xFF85B8D8),
    );
  }

  // Orman - Dogal yesil huzur
  factory ThemeColors.orman() {
    return ThemeColors(
      backgroundColor: const Color(0xFFF2F7F2),
      surfaceColor: const Color(0xFFFFFFFF),
      primaryColor: const Color(0xFF4A8B5C),
      secondaryColor: const Color(0xFF6AAF7B),
      tileBorderColor: const Color(0xFFC8DFC8),
      tileEmptyColor: const Color(0xFFFFFFFF),
      tileFilledColor: const Color(0xFFEDF5ED),
      textColor: const Color(0xFF2D5A3D),
      textSecondaryColor: const Color(0xFF6B9B7B),
    );
  }

  // Gun Batimi - Sicak turuncu tonlar
  factory ThemeColors.gunBatimi() {
    return ThemeColors(
      backgroundColor: const Color(0xFF1F1215),
      surfaceColor: const Color(0xFF2C1A1F),
      primaryColor: const Color(0xFFE8734A),
      secondaryColor: const Color(0xFFF4A261),
      tileBorderColor: const Color(0xFF4A2C32),
      tileEmptyColor: const Color(0xFF2C1A1F),
      tileFilledColor: const Color(0xFF3A2229),
      textColor: const Color(0xFFF8E8E0),
      textSecondaryColor: const Color(0xFFC49888),
    );
  }

  // Kiraz Cicegi - Zarif pembe Japon esintisi
  factory ThemeColors.kiraz() {
    return ThemeColors(
      backgroundColor: const Color(0xFFFFF5F7),
      surfaceColor: const Color(0xFFFFFFFF),
      primaryColor: const Color(0xFFD4698A),
      secondaryColor: const Color(0xFFE88BA7),
      tileBorderColor: const Color(0xFFF0D0DA),
      tileEmptyColor: const Color(0xFFFFFFFF),
      tileFilledColor: const Color(0xFFFFF0F3),
      textColor: const Color(0xFF6B2E42),
      textSecondaryColor: const Color(0xFFA06078),
    );
  }

  // ===== ELMAS =====

  // Obsidyen - Siyah + altin zarif vurgu
  factory ThemeColors.obsidian() {
    return ThemeColors(
      backgroundColor: const Color(0xFF121212),
      surfaceColor: const Color(0xFF1E1E1E),
      primaryColor: const Color(0xFFD4AF37),
      secondaryColor: const Color(0xFFE5C158),
      tileBorderColor: const Color(0xFF3A3A3A),
      tileEmptyColor: const Color(0xFF1E1E1E),
      tileFilledColor: const Color(0xFF2A2A2A),
      textColor: const Color(0xFFF5F0E1),
      textSecondaryColor: const Color(0xFFA09880),
    );
  }

  // Kutup - Buzul mavisi cam hissi
  factory ThemeColors.kutup() {
    return ThemeColors(
      backgroundColor: const Color(0xFFE8F4F8),
      surfaceColor: const Color(0xFFF5FBFD),
      primaryColor: const Color(0xFF3B97B8),
      secondaryColor: const Color(0xFF5CB8D6),
      tileBorderColor: const Color(0xFFB8D8E8),
      tileEmptyColor: const Color(0xFFF5FBFD),
      tileFilledColor: const Color(0xFFE0F0F7),
      textColor: const Color(0xFF1A4A5C),
      textSecondaryColor: const Color(0xFF5A8A9C),
    );
  }

  // Neon Siber - Gelecekten gelen neon isiklar
  factory ThemeColors.neon() {
    return ThemeColors(
      backgroundColor: const Color(0xFF0A0A1A),
      surfaceColor: const Color(0xFF12122A),
      primaryColor: const Color(0xFF00F5D4),
      secondaryColor: const Color(0xFFFF6B9D),
      tileBorderColor: const Color(0xFF2A2A4A),
      tileEmptyColor: const Color(0xFF12122A),
      tileFilledColor: const Color(0xFF1A1A36),
      textColor: const Color(0xFFE0F0FF),
      textSecondaryColor: const Color(0xFF7A8AAA),
    );
  }

  // Ametist - Mistik mor derinlik
  factory ThemeColors.ametist() {
    return ThemeColors(
      backgroundColor: const Color(0xFF150E20),
      surfaceColor: const Color(0xFF1E1530),
      primaryColor: const Color(0xFFB36AE2),
      secondaryColor: const Color(0xFFD48EF7),
      tileBorderColor: const Color(0xFF3A2855),
      tileEmptyColor: const Color(0xFF1E1530),
      tileFilledColor: const Color(0xFF281E3E),
      textColor: const Color(0xFFE8DDF5),
      textSecondaryColor: const Color(0xFF9A85B5),
    );
  }

  // Galaksi - Sonsuz uzayin karanligi
  factory ThemeColors.galaksi() {
    return ThemeColors(
      backgroundColor: const Color(0xFF080818),
      surfaceColor: const Color(0xFF101025),
      primaryColor: const Color(0xFF6C63FF),
      secondaryColor: const Color(0xFFFF6584),
      tileBorderColor: const Color(0xFF252545),
      tileEmptyColor: const Color(0xFF101025),
      tileFilledColor: const Color(0xFF181835),
      textColor: const Color(0xFFE8E8FF),
      textSecondaryColor: const Color(0xFF8888BB),
    );
  }

  // ===== VIP =====

  // VIP Elite - Premium siyah + altin
  factory ThemeColors.vipElite() {
    return ThemeColors(
      backgroundColor: const Color(0xFF0C0C0C),
      surfaceColor: const Color(0xFF161616),
      primaryColor: const Color(0xFFD4A574),
      secondaryColor: const Color(0xFFE2B887),
      tileBorderColor: const Color(0xFF2E2E2E),
      tileEmptyColor: const Color(0xFF161616),
      tileFilledColor: const Color(0xFF202020),
      textColor: const Color(0xFFF5F0E8),
      textSecondaryColor: const Color(0xFF9A9080),
    );
  }
}
