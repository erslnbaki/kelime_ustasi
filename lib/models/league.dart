import 'package:flutter/material.dart';

enum LeagueTier {
  bronz(1, 'Bronz', Icons.shield, Color(0xFFCD7F32)),
  gumus(2, 'Gümüş', Icons.shield, Color(0xFFC0C0C0)),
  altin(3, 'Altın', Icons.shield, Color(0xFFFFD700)),
  platin(4, 'Platin', Icons.diamond, Color(0xFFE5E4E2)),
  elmas(5, 'Elmas', Icons.diamond, Color(0xFF00BFFF)),
  usta(6, 'Usta', Icons.workspace_premium, Color(0xFF9B59B6)),
  sahane(7, 'Şahane', Icons.emoji_events, Color(0xFFFF4500));

  final int value;
  final String name;
  final IconData icon;
  final Color color;

  const LeagueTier(this.value, this.name, this.icon, this.color);

  static LeagueTier fromValue(int value) {
    return LeagueTier.values.firstWhere(
      (l) => l.value == value,
      orElse: () => LeagueTier.bronz,
    );
  }

  LeagueTier? get nextLeague {
    if (value >= 7) return null;
    return LeagueTier.fromValue(value + 1);
  }

  LeagueTier? get previousLeague {
    if (value <= 1) return null;
    return LeagueTier.fromValue(value - 1);
  }
}
