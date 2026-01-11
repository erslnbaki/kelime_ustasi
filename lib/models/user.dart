class User {
  int gold;
  int diamond;
  bool isVip;
  DateTime? vipExpiryDate;
  int dailyAdCount;
  DateTime lastAdWatchDate;
  String? currentAvatar;
  String? currentFrame;
  List<String> ownedAvatars;
  List<String> ownedFrames;
  int currentLeague;
  int weeklyScore;
  Map<String, int> statistics; // games_played, games_won, total_guesses, etc.

  User({
    this.gold = 500, // Başlangıç altını
    this.diamond = 0,
    this.isVip = false,
    this.vipExpiryDate,
    this.dailyAdCount = 0,
    DateTime? lastAdWatchDate,
    this.currentAvatar,
    this.currentFrame,
    List<String>? ownedAvatars,
    List<String>? ownedFrames,
    this.currentLeague = 1,
    this.weeklyScore = 0,
    Map<String, int>? statistics,
  })  : lastAdWatchDate = lastAdWatchDate ?? DateTime.now(),
        ownedAvatars = ownedAvatars ?? ['default'],
        ownedFrames = ownedFrames ?? ['default'],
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

  Map<String, dynamic> toJson() {
    return {
      'gold': gold,
      'diamond': diamond,
      'isVip': isVip,
      'vipExpiryDate': vipExpiryDate?.toIso8601String(),
      'dailyAdCount': dailyAdCount,
      'lastAdWatchDate': lastAdWatchDate.toIso8601String(),
      'currentAvatar': currentAvatar,
      'currentFrame': currentFrame,
      'ownedAvatars': ownedAvatars,
      'ownedFrames': ownedFrames,
      'currentLeague': currentLeague,
      'weeklyScore': weeklyScore,
      'statistics': statistics,
    };
  }

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      gold: json['gold'] ?? 500,
      diamond: json['diamond'] ?? 0,
      isVip: json['isVip'] ?? false,
      vipExpiryDate: json['vipExpiryDate'] != null
          ? DateTime.parse(json['vipExpiryDate'])
          : null,
      dailyAdCount: json['dailyAdCount'] ?? 0,
      lastAdWatchDate: json['lastAdWatchDate'] != null
          ? DateTime.parse(json['lastAdWatchDate'])
          : DateTime.now(),
      currentAvatar: json['currentAvatar'],
      currentFrame: json['currentFrame'],
      ownedAvatars: List<String>.from(json['ownedAvatars'] ?? ['default']),
      ownedFrames: List<String>.from(json['ownedFrames'] ?? ['default']),
      currentLeague: json['currentLeague'] ?? 1,
      weeklyScore: json['weeklyScore'] ?? 0,
      statistics: Map<String, int>.from(json['statistics'] ?? {}),
    );
  }

  bool canWatchAd() {
    final now = DateTime.now();
    if (now.day != lastAdWatchDate.day ||
        now.month != lastAdWatchDate.month ||
        now.year != lastAdWatchDate.year) {
      return true; // Yeni gün, reklam sayacı sıfırlanır
    }
    return dailyAdCount < 5;
  }

  void resetDailyAdCount() {
    final now = DateTime.now();
    if (now.day != lastAdWatchDate.day ||
        now.month != lastAdWatchDate.month ||
        now.year != lastAdWatchDate.year) {
      dailyAdCount = 0;
      lastAdWatchDate = now;
    }
  }
}
