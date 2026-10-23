class User {
  String? displayName;
  int gold;
  int diamond;
  int experience;
  bool isVip;
  DateTime? vipExpiryDate;
  int dailyAdCount;
  DateTime lastAdWatchDate;
  String? currentAvatar;
  String? currentTheme;
  List<String> ownedAvatars;
  List<String> ownedThemes;
  int currentLeague;
  int weeklyScore;
  Map<String, int> statistics;

  // Gunun kelimesi
  DateTime? lastDailyWordDate;
  int dailyWordStreak;
  bool completedDailyWordToday;

  // Gunluk giris bonusu
  DateTime? lastLoginDate;
  int loginStreak;

  // Ucretsiz oyun reklamlari (altin bitince reklam izle, oyna - 3/gun)
  int dailyFreeGameAdCount;
  DateTime? lastFreeGameAdDate;

  // Oyun sonu 2x reklam (5/gun)
  int daily2xAdCount;
  DateTime? last2xAdDate;

  // Gunluk hediye kutusu (reklamli - 1/gun)
  DateTime? lastGiftBoxDate;

  // Ucretsiz ipucu haklari
  int freeHints;

  // VIP bonus takibi
  DateTime? lastVipBonusDate;
  DateTime? lastVipDiamondDate;

  // Ses ayarlari
  bool soundEnabled;
  bool musicEnabled;

  // Bildirim ayarlari
  bool notificationsEnabled;

  User({
    this.displayName,
    this.gold = 100,
    this.diamond = 5,
    this.experience = 0,
    this.isVip = false,
    this.vipExpiryDate,
    this.dailyAdCount = 0,
    DateTime? lastAdWatchDate,
    this.currentAvatar,
    this.currentTheme,
    List<String>? ownedAvatars,
    List<String>? ownedThemes,
    this.currentLeague = 1,
    this.weeklyScore = 0,
    Map<String, int>? statistics,
    this.lastDailyWordDate,
    this.dailyWordStreak = 0,
    this.completedDailyWordToday = false,
    this.lastLoginDate,
    this.loginStreak = 0,
    this.dailyFreeGameAdCount = 0,
    this.lastFreeGameAdDate,
    this.daily2xAdCount = 0,
    this.last2xAdDate,
    this.lastGiftBoxDate,
    this.freeHints = 1,
    this.lastVipBonusDate,
    this.lastVipDiamondDate,
    this.soundEnabled = true,
    this.musicEnabled = false,
    this.notificationsEnabled = true,
  })  : lastAdWatchDate = lastAdWatchDate ?? DateTime.now(),
        ownedAvatars = ownedAvatars ?? ['sevimli_kitap_kurdu'],
        ownedThemes = ownedThemes ?? ['default'],
        statistics = statistics ??
            {
              'games_played': 0,
              'games_won': 0,
              'total_guesses': 0,
              'perfect_games': 0,
              'four_letter_wins': 0,
              'five_letter_wins': 0,
              'six_letter_wins': 0,
            };

  // Kumulatif XP tablosu (seviye 2'ye ulasmak icin 100 XP, seviye 3 icin 250, ...)
  static const List<int> _cumulativeXpTable = [
    0,      // Seviye 1 (baslangic)
    100,    // Seviye 2
    250,    // Seviye 3
    450,    // Seviye 4
    700,    // Seviye 5
    1000,   // Seviye 6
    1400,   // Seviye 7
    1900,   // Seviye 8
    2500,   // Seviye 9
    3200,   // Seviye 10
    4000,   // Seviye 11
    5000,   // Seviye 12
    6200,   // Seviye 13
    7600,   // Seviye 14
    9200,   // Seviye 15
    11000,  // Seviye 16
    13000,  // Seviye 17
    15500,  // Seviye 18
    18500,  // Seviye 19
    22000,  // Seviye 20
  ];

  int get level {
    for (int i = _cumulativeXpTable.length - 1; i >= 0; i--) {
      if (experience >= _cumulativeXpTable[i]) {
        return i + 1;
      }
    }
    return 1;
  }

  int get xpForCurrentLevel {
    final lvl = level;
    if (lvl <= 1) return experience;
    return experience - _cumulativeXpTable[lvl - 1];
  }

  int get xpRequiredForNextLevel {
    final lvl = level;
    if (lvl >= _cumulativeXpTable.length) {
      return 3500;
    }
    return _cumulativeXpTable[lvl] - _cumulativeXpTable[lvl - 1];
  }

  Map<String, dynamic> toJson() {
    return {
      'displayName': displayName,
      'gold': gold,
      'diamond': diamond,
      'experience': experience,
      'isVip': isVip,
      'vipExpiryDate': vipExpiryDate?.toIso8601String(),
      'dailyAdCount': dailyAdCount,
      'lastAdWatchDate': lastAdWatchDate.toIso8601String(),
      'currentAvatar': currentAvatar,
      'currentTheme': currentTheme,
      'ownedAvatars': ownedAvatars,
      'ownedThemes': ownedThemes,
      'currentLeague': currentLeague,
      'weeklyScore': weeklyScore,
      'statistics': statistics,
      'lastDailyWordDate': lastDailyWordDate?.toIso8601String(),
      'dailyWordStreak': dailyWordStreak,
      'completedDailyWordToday': completedDailyWordToday,
      'lastLoginDate': lastLoginDate?.toIso8601String(),
      'loginStreak': loginStreak,
      'dailyFreeGameAdCount': dailyFreeGameAdCount,
      'lastFreeGameAdDate': lastFreeGameAdDate?.toIso8601String(),
      'daily2xAdCount': daily2xAdCount,
      'last2xAdDate': last2xAdDate?.toIso8601String(),
      'lastGiftBoxDate': lastGiftBoxDate?.toIso8601String(),
      'freeHints': freeHints,
      'lastVipBonusDate': lastVipBonusDate?.toIso8601String(),
      'lastVipDiamondDate': lastVipDiamondDate?.toIso8601String(),
      'soundEnabled': soundEnabled,
      'musicEnabled': musicEnabled,
      'notificationsEnabled': notificationsEnabled,
    };
  }

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      displayName: json['displayName'],
      gold: json['gold'] ?? 100,
      diamond: json['diamond'] ?? 5,
      experience: json['experience'] ?? 0,
      isVip: json['isVip'] ?? false,
      vipExpiryDate: json['vipExpiryDate'] != null
          ? DateTime.parse(json['vipExpiryDate'])
          : null,
      dailyAdCount: json['dailyAdCount'] ?? 0,
      lastAdWatchDate: json['lastAdWatchDate'] != null
          ? DateTime.parse(json['lastAdWatchDate'])
          : DateTime.now(),
      currentAvatar: json['currentAvatar'],
      currentTheme: json['currentTheme'],
      ownedAvatars: List<String>.from(json['ownedAvatars'] ?? ['sevimli_kitap_kurdu']),
      ownedThemes: List<String>.from(json['ownedThemes'] ?? ['default']),
      currentLeague: json['currentLeague'] ?? 1,
      weeklyScore: json['weeklyScore'] ?? 0,
      statistics: Map<String, int>.from(json['statistics'] ?? {}),
      lastDailyWordDate: json['lastDailyWordDate'] != null
          ? DateTime.parse(json['lastDailyWordDate'])
          : null,
      dailyWordStreak: json['dailyWordStreak'] ?? 0,
      completedDailyWordToday: json['completedDailyWordToday'] ?? false,
      lastLoginDate: json['lastLoginDate'] != null
          ? DateTime.parse(json['lastLoginDate'])
          : null,
      loginStreak: json['loginStreak'] ?? 0,
      dailyFreeGameAdCount: json['dailyFreeGameAdCount'] ?? 0,
      lastFreeGameAdDate: json['lastFreeGameAdDate'] != null
          ? DateTime.parse(json['lastFreeGameAdDate'])
          : null,
      daily2xAdCount: json['daily2xAdCount'] ?? 0,
      last2xAdDate: json['last2xAdDate'] != null
          ? DateTime.parse(json['last2xAdDate'])
          : null,
      lastGiftBoxDate: json['lastGiftBoxDate'] != null
          ? DateTime.parse(json['lastGiftBoxDate'])
          : null,
      freeHints: json['freeHints'] ?? 0,
      lastVipBonusDate: json['lastVipBonusDate'] != null
          ? DateTime.parse(json['lastVipBonusDate'])
          : null,
      lastVipDiamondDate: json['lastVipDiamondDate'] != null
          ? DateTime.parse(json['lastVipDiamondDate'])
          : null,
      soundEnabled: json['soundEnabled'] ?? true,
      musicEnabled: json['musicEnabled'] ?? false,
      notificationsEnabled: json['notificationsEnabled'] ?? true,
    );
  }

  // Ana sayfa reklam izle (sınırsız)
  bool canWatchAd() {
    return true;
  }

  void resetDailyAdCount() {
    // Ana sayfa reklamı artık sınırsız, reset gerekmiyor
  }

  // Oyun sonu 2x reklam (5/gün)
  bool canWatch2xAd() {
    final now = DateTime.now();
    if (last2xAdDate == null ||
        now.day != last2xAdDate!.day ||
        now.month != last2xAdDate!.month ||
        now.year != last2xAdDate!.year) {
      return true;
    }
    return daily2xAdCount < 5;
  }

  void resetDaily2xAdCount() {
    final now = DateTime.now();
    if (last2xAdDate == null ||
        now.day != last2xAdDate!.day ||
        now.month != last2xAdDate!.month ||
        now.year != last2xAdDate!.year) {
      daily2xAdCount = 0;
      last2xAdDate = now;
    }
  }

  int get remaining2xAds {
    resetDaily2xAdCount();
    return 5 - daily2xAdCount;
  }

  // Ucretsiz oyun reklami (3/gun)
  bool canWatchFreeGameAd() {
    final now = DateTime.now();
    if (lastFreeGameAdDate == null) return true;
    if (now.day != lastFreeGameAdDate!.day ||
        now.month != lastFreeGameAdDate!.month ||
        now.year != lastFreeGameAdDate!.year) {
      return true;
    }
    return dailyFreeGameAdCount < 3;
  }

  void resetDailyFreeGameAdCount() {
    final now = DateTime.now();
    if (lastFreeGameAdDate == null ||
        now.day != lastFreeGameAdDate!.day ||
        now.month != lastFreeGameAdDate!.month ||
        now.year != lastFreeGameAdDate!.year) {
      dailyFreeGameAdCount = 0;
      lastFreeGameAdDate = now;
    }
  }

  int get remainingFreeGameAds {
    resetDailyFreeGameAdCount();
    return 3 - dailyFreeGameAdCount;
  }

  // Gunluk hediye kutusu (1/gun)
  bool canClaimGiftBox() {
    final now = DateTime.now();
    if (lastGiftBoxDate == null) return true;
    return now.day != lastGiftBoxDate!.day ||
        now.month != lastGiftBoxDate!.month ||
        now.year != lastGiftBoxDate!.year;
  }

  // Gunun kelimesi metodlari
  bool canPlayDailyWord() {
    if (lastDailyWordDate == null) return true;

    final now = DateTime.now();
    return now.day != lastDailyWordDate!.day ||
        now.month != lastDailyWordDate!.month ||
        now.year != lastDailyWordDate!.year;
  }

  void resetDailyWordStatus() {
    if (canPlayDailyWord()) {
      completedDailyWordToday = false;
    }
  }
}
