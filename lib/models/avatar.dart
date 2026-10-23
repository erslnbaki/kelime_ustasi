import 'package:flutter/material.dart';

enum AvatarRarity {
  free,
  common,
  rare,
  legendary,
}

enum CurrencyType {
  gold,
  diamond,
}

class Avatar {
  final String id;
  final String name;
  final String imagePath;
  final AvatarRarity rarity;
  final int price;
  final CurrencyType currencyType;
  final int requiredLevel;

  const Avatar({
    required this.id,
    required this.name,
    required this.imagePath,
    required this.rarity,
    this.price = 0,
    this.currencyType = CurrencyType.gold,
    this.requiredLevel = 0,
  });

  bool get isFree => rarity == AvatarRarity.free;

  String get assetPath => 'assets/avatars/$imagePath';

  Color get rarityColor {
    switch (rarity) {
      case AvatarRarity.free:
        return Colors.grey;
      case AvatarRarity.common:
        return const Color(0xFF4CAF50);
      case AvatarRarity.rare:
        return const Color(0xFF9C27B0);
      case AvatarRarity.legendary:
        return const Color(0xFFFFD700);
    }
  }

  String get rarityName {
    switch (rarity) {
      case AvatarRarity.free:
        return 'Ucretsiz';
      case AvatarRarity.common:
        return 'Yaygin';
      case AvatarRarity.rare:
        return 'Nadir';
      case AvatarRarity.legendary:
        return 'Efsanevi';
    }
  }

  static List<Avatar> getAllAvatars() {
    return const [
      // --- UCRETSIZ ---
      Avatar(
        id: 'sevimli_kitap_kurdu',
        name: 'Sevimli Kitap Kurdu',
        imagePath: 'Sevimli Kitap Kurdu.png',
        rarity: AvatarRarity.free,
      ),
      Avatar(
        id: 'harf_ciragi',
        name: 'Harf Ciragi',
        imagePath: 'Harf Çırağı.png',
        rarity: AvatarRarity.free,
      ),
      Avatar(
        id: 'kelime_comezi',
        name: 'Kelime Comezi',
        imagePath: 'Kelime Çömezi.png',
        rarity: AvatarRarity.free,
      ),

      // --- YAYGIN (Altinla satin alinir) ---
      Avatar(
        id: 'bilge_ogrenci',
        name: 'Bilge Ogrenci',
        imagePath: 'Bilge Öğrenci.png',
        rarity: AvatarRarity.common,
        price: 400,
        currencyType: CurrencyType.gold,
      ),
      Avatar(
        id: 'kelime_ozani',
        name: 'Kelime Ozani',
        imagePath: 'Kelime Ozanı.png',
        rarity: AvatarRarity.common,
        price: 600,
        currencyType: CurrencyType.gold,
      ),
      Avatar(
        id: 'gizemli_kasif',
        name: 'Gizemli Kasif',
        imagePath: 'Gizemli Kaşif.png',
        rarity: AvatarRarity.common,
        price: 600,
        currencyType: CurrencyType.gold,
      ),
      Avatar(
        id: 'harf_sovalyesi',
        name: 'Harf Sovalyesi',
        imagePath: 'Harf Şövalyesi.png',
        rarity: AvatarRarity.common,
        price: 800,
        currencyType: CurrencyType.gold,
      ),

      // --- NADIR (Elmas + seviye gerektirir) ---
      Avatar(
        id: 'efsanevi_destan_anlaticisi',
        name: 'Efsanevi Destan Anlaticisi',
        imagePath: 'Efsanevi Destan Anlatıcısı.png',
        rarity: AvatarRarity.rare,
        price: 150,
        currencyType: CurrencyType.diamond,
        requiredLevel: 5,
      ),
      Avatar(
        id: 'mistik_hece_cadisi',
        name: 'Mistik Hece Cadisi',
        imagePath: 'Mistik Hece Cadısı.png',
        rarity: AvatarRarity.rare,
        price: 200,
        currencyType: CurrencyType.diamond,
        requiredLevel: 8,
      ),
      Avatar(
        id: 'runlerin_efendisi',
        name: 'Runlerin Efendisi',
        imagePath: 'Rünlerin Efendisi.png',
        rarity: AvatarRarity.rare,
        price: 200,
        currencyType: CurrencyType.diamond,
        requiredLevel: 8,
      ),

      // --- EFSANEVI (Yuksek elmas + yuksek seviye) ---
      Avatar(
        id: 'murekkep_ejderi',
        name: 'Murekkep Ejderi',
        imagePath: 'Mürekkep Ejderi.png',
        rarity: AvatarRarity.legendary,
        price: 500,
        currencyType: CurrencyType.diamond,
        requiredLevel: 12,
      ),
      Avatar(
        id: 'ebedi_soz_ustadi',
        name: 'Ebedi Soz Ustadi',
        imagePath: 'Ebedi Söz Üstadı.png',
        rarity: AvatarRarity.legendary,
        price: 800,
        currencyType: CurrencyType.diamond,
        requiredLevel: 15,
      ),
      Avatar(
        id: 'nebula_dil_ustadi',
        name: 'Nebula Dil Ustadi',
        imagePath: 'Nebula Dil Üstadı.png',
        rarity: AvatarRarity.legendary,
        price: 1200,
        currencyType: CurrencyType.diamond,
        requiredLevel: 20,
      ),
    ];
  }

  static Avatar? getById(String id) {
    try {
      return getAllAvatars().firstWhere((a) => a.id == id);
    } catch (e) {
      return null;
    }
  }

  static List<Avatar> getByRarity(AvatarRarity rarity) {
    return getAllAvatars().where((a) => a.rarity == rarity).toList();
  }
}
