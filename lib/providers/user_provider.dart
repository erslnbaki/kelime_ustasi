import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/user.dart';
import '../models/avatar.dart';
import '../models/game_theme.dart';
import '../services/supabase_service.dart';
import '../services/revenue_cat_service.dart';
import '../services/sound_service.dart';
import '../services/notification_service.dart';
import '../services/play_games_service.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

class UserProvider with ChangeNotifier {
  User _user = User();
  final SupabaseService _supabase = SupabaseService();
  final RevenueCatService _revenueCat = RevenueCatService();

  User get user => _user;
  String get displayName => _user.displayName ?? 'Oyuncu';
  bool get hasDisplayName => _user.displayName != null && _user.displayName!.isNotEmpty;
  bool get isGoogleUser => _supabase.isGoogleUser;
  String? get userEmail => _supabase.userEmail;

  UserProvider() {
    _loadUser();
  }

  Future<void> _loadUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString('user');
    if (userJson != null) {
      _user = User.fromJson(json.decode(userJson));
      _user.resetDailyAdCount(); // Günlük reklam sayacını kontrol et

      // Ücretsiz avatarları ve temaları otomatik ekle
      _ensureFreeAvatars();
      _ensureFreeThemes();

      notifyListeners();
    } else {
      // İlk kez yükleniyor, ücretsiz öğeleri ekle
      _ensureFreeAvatars();
      _ensureFreeThemes();
    }

    // Supabase profil senkronizasyonu
    _syncToSupabase();

    // RevenueCat VIP durumu senkronizasyonu
    _syncVipStatusFromRevenueCat();
    _listenToRevenueCatUpdates();

    // Ses ayarlarını SoundService'e senkronize et
    SoundService().updateSettings(
      sound: _user.soundEnabled,
      music: _user.musicEnabled,
    );

    // Bildirimler açıksa günlük bildirimleri planla
    if (_user.notificationsEnabled) {
      NotificationService().scheduleDailyNotifications();
    }
  }

  Future<void> _syncToSupabase() async {
    try {
      await _supabase.syncProfile(
        avatarId: _user.currentAvatar ?? 'sevimli_kitap_kurdu',
        level: _user.level,
        displayName: _user.displayName,
        currentLeague: _user.currentLeague,
      );
      // Lig bilgisini Supabase'den al
      await syncLeagueFromSupabase();
    } catch (e) {
      // Offline modda sessizce devam et
    }
  }

  Future<void> syncLeagueFromSupabase() async {
    try {
      final profile = await _supabase.getUserProfile();
      if (profile != null) {
        final supabaseLeague = profile['current_league'] as int? ?? 1;
        final supabaseWeeklyScore = profile['weekly_score'] as int? ?? 0;
        if (_user.currentLeague != supabaseLeague ||
            _user.weeklyScore != supabaseWeeklyScore) {
          _user.currentLeague = supabaseLeague;
          _user.weeklyScore = supabaseWeeklyScore;
          notifyListeners();
          _saveUser();
        }
        // Lig başarım kontrolleri
        if (supabaseLeague >= 2) {
          PlayGamesService().unlockAchievement(PlayGamesService.ligYukselisi);
        }
        if (supabaseLeague >= 5) {
          PlayGamesService().unlockAchievement(PlayGamesService.elmasLig);
        }
      }
    } catch (e) {
      // Offline modda sessizce devam et
    }
  }

  void _ensureFreeAvatars() {
    final freeAvatars = Avatar.getAllAvatars()
        .where((a) => a.isFree)
        .map((a) => a.id)
        .toList();

    for (final avatarId in freeAvatars) {
      if (!_user.ownedAvatars.contains(avatarId)) {
        _user.ownedAvatars.add(avatarId);
      }
    }
  }

  void _ensureFreeThemes() {
    // Eski tema ID'lerini yeni ID'lere migrate et
    _migrateThemeIds();

    final freeThemes = GameTheme.getAllThemes()
        .where((t) => t.isFree)
        .map((t) => t.id)
        .toList();

    for (final themeId in freeThemes) {
      if (!_user.ownedThemes.contains(themeId)) {
        _user.ownedThemes.add(themeId);
      }
    }
  }

  void _migrateThemeIds() {
    const idMap = {
      'dark_theme': 'gece',
      'arctic': 'kutup',
      'neon_cyber': 'neon',
    };

    for (final entry in idMap.entries) {
      if (_user.ownedThemes.contains(entry.key)) {
        _user.ownedThemes.remove(entry.key);
        if (!_user.ownedThemes.contains(entry.value)) {
          _user.ownedThemes.add(entry.value);
        }
      }
    }

    // currentTheme eski ID ise güncelle
    if (_user.currentTheme != null && idMap.containsKey(_user.currentTheme)) {
      _user.currentTheme = idMap[_user.currentTheme];
    }

    // Artık var olmayan tema seçiliyse varsayılana dön
    if (_user.currentTheme != null && GameTheme.getById(_user.currentTheme!) == null) {
      _user.currentTheme = 'default';
    }
  }

  Future<void> _saveUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userData = _user.toJson();
    await prefs.setString('user', json.encode(userData));
    // Google ile giris yapildiysa Supabase'e de yedekle
    if (_supabase.isGoogleUser) {
      _supabase.saveUserData(userData);
    }
  }

  // Altın işlemleri
  bool canAfford(int cost) {
    return _user.gold >= cost;
  }

  void addGold(int amount) {
    _user.gold += amount;
    notifyListeners();
    _saveUser();
  }

  void spendGold(int amount) {
    if (canAfford(amount)) {
      _user.gold -= amount;
      notifyListeners();
      _saveUser();
    }
  }

  // Elmas işlemleri
  void addDiamond(int amount) {
    _user.diamond += amount;
    notifyListeners();
    _saveUser();
  }

  void spendDiamond(int amount) {
    if (_user.diamond >= amount) {
      _user.diamond -= amount;
      notifyListeners();
      _saveUser();
    }
  }

  // Ana sayfa reklam izleme (sınırsız) — +25 altın
  Future<bool> watchAd() async {
    addGold(25);
    notifyListeners();
    await _saveUser();
    return true;
  }

  // Oyun sonu 2x reklam (5/gün)
  bool canWatch2xAd() {
    _user.resetDaily2xAdCount();
    return _user.canWatch2xAd();
  }

  int getRemaining2xAds() {
    _user.resetDaily2xAdCount();
    return 5 - _user.daily2xAdCount;
  }

  Future<bool> watch2xAd() async {
    _user.resetDaily2xAdCount();

    if (_user.canWatch2xAd()) {
      _user.daily2xAdCount++;
      _user.last2xAdDate = DateTime.now();
      notifyListeners();
      await _saveUser();
      return true;
    }
    return false;
  }

  // ========== VIP İŞLEMLERİ (RevenueCat) ==========

  Future<bool> purchaseVipWithRevenueCat() async {
    final success = await _revenueCat.purchaseMonthlyVip();
    if (success) {
      final wasVip = _user.isVip;
      _user.isVip = true;

      // Bitiş tarihini al
      final expiry = await _revenueCat.getVipExpiryDate();
      _user.vipExpiryDate = expiry;

      // İlk aktivasyon bonusu: +50 elmas (ayda bir kez)
      final now = DateTime.now();
      if (_user.lastVipDiamondDate == null ||
          now.month != _user.lastVipDiamondDate!.month ||
          now.year != _user.lastVipDiamondDate!.year) {
        addDiamond(50);
        _user.lastVipDiamondDate = now;
      }

      // VIP temasını aç
      if (!_user.ownedThemes.contains('vip_theme')) {
        _user.ownedThemes.add('vip_theme');
      }

      notifyListeners();
      await _saveUser();

      if (!wasVip) {
        // İlk kez VIP oldu - Supabase'e de bildir
        await _syncToSupabase();
      }
      return true;
    }
    return false;
  }

  Future<bool> restoreVipPurchases() async {
    final success = await _revenueCat.restorePurchases();
    if (success) {
      _user.isVip = true;
      final expiry = await _revenueCat.getVipExpiryDate();
      _user.vipExpiryDate = expiry;

      if (!_user.ownedThemes.contains('vip_theme')) {
        _user.ownedThemes.add('vip_theme');
      }

      notifyListeners();
      await _saveUser();
      return true;
    }
    return false;
  }

  Future<void> _syncVipStatusFromRevenueCat() async {
    try {
      final isActive = await _revenueCat.isVipActive();
      if (isActive) {
        _user.isVip = true;
        final expiry = await _revenueCat.getVipExpiryDate();
        _user.vipExpiryDate = expiry;

        if (!_user.ownedThemes.contains('vip_theme')) {
          _user.ownedThemes.add('vip_theme');
        }
      } else if (_user.isVip) {
        // RevenueCat'te aktif değil ama lokalde VIP — abonelik bitmiş
        _user.isVip = false;
        _user.vipExpiryDate = null;
        // VIP temasını kaldırma — satın almış olabilir
      }
      notifyListeners();
      _saveUser();
    } catch (e) {
      // Offline modda sessizce devam et
    }
  }

  void _listenToRevenueCatUpdates() {
    _revenueCat.addCustomerInfoListener((CustomerInfo info) {
      final isActive =
          info.entitlements.all[RevenueCatService.entitlementId]?.isActive ??
              false;

      if (isActive && !_user.isVip) {
        // Yeniden abone oldu
        _user.isVip = true;
        if (!_user.ownedThemes.contains('vip_theme')) {
          _user.ownedThemes.add('vip_theme');
        }
        notifyListeners();
        _saveUser();
      } else if (!isActive && _user.isVip) {
        // Abonelik iptal / süresi doldu
        _user.isVip = false;
        _user.vipExpiryDate = null;
        notifyListeners();
        _saveUser();
      }
    });
  }

  void checkVipStatus() {
    // Artık RevenueCat yönetiyor, lokal kontrol yedek
    if (_user.isVip && _user.vipExpiryDate != null) {
      if (_user.vipExpiryDate!.isBefore(DateTime.now())) {
        _user.isVip = false;
        notifyListeners();
        _saveUser();
      }
    }
  }

  // ========== ELMAS SATIN ALMA (RevenueCat Consumable) ==========

  Future<int?> purchaseGems(String productId) async {
    final totalGems = await _revenueCat.purchaseGems(productId);
    if (totalGems != null && totalGems > 0) {
      addDiamond(totalGems);
      return totalGems;
    }
    return null;
  }

  // İstatistikler
  void updateStatistics(String key, int value) {
    _user.statistics[key] = (_user.statistics[key] ?? 0) + value;
    notifyListeners();
    _saveUser();
  }

  void incrementStatistic(String key) {
    updateStatistics(key, 1);
  }

  // ========== AVATAR SiSTEMi ==========

  Avatar? get selectedAvatar {
    if (_user.currentAvatar == null) return Avatar.getById('sevimli_kitap_kurdu');
    return Avatar.getById(_user.currentAvatar!);
  }

  bool ownsAvatar(String avatarId) {
    return _user.ownedAvatars.contains(avatarId);
  }

  bool canBuyAvatar(Avatar avatar) {
    if (ownsAvatar(avatar.id)) return false;
    if (avatar.isFree) return true;
    if (_user.level < avatar.requiredLevel) return false;
    if (avatar.currencyType == CurrencyType.gold) {
      return _user.gold >= avatar.price;
    } else {
      return _user.diamond >= avatar.price;
    }
  }

  bool meetsLevelRequirement(Avatar avatar) {
    return _user.level >= avatar.requiredLevel;
  }

  Future<bool> purchaseAvatar(Avatar avatar) async {
    if (ownsAvatar(avatar.id)) return false;
    if (avatar.isFree) {
      _user.ownedAvatars.add(avatar.id);
      notifyListeners();
      await _saveUser();
      return true;
    }
    if (_user.level < avatar.requiredLevel) return false;

    if (avatar.currencyType == CurrencyType.gold) {
      if (_user.gold < avatar.price) return false;
      _user.gold -= avatar.price;
    } else {
      if (_user.diamond < avatar.price) return false;
      _user.diamond -= avatar.price;
    }
    _user.ownedAvatars.add(avatar.id);
    PlayGamesService().incrementAchievement(PlayGamesService.koleksiyoncu, 1);
    notifyListeners();
    await _saveUser();
    return true;
  }

  Future<void> selectAvatar(String avatarId) async {
    if (ownsAvatar(avatarId)) {
      _user.currentAvatar = avatarId;
      notifyListeners();
      await _saveUser();
      // Supabase'e de gonder ki siralama ekraninda guncellensin
      try {
        await _supabase.syncProfile(
          avatarId: avatarId,
          level: _user.level,
          displayName: _user.displayName,
          currentLeague: _user.currentLeague,
        );
      } catch (e) {
        // Offline modda sessizce devam et
      }
    }
  }

  // XP ekleme
  void addExperience(int amount) {
    final oldLevel = _user.level;
    _user.experience += amount;
    final newLevel = _user.level;
    notifyListeners();
    _saveUser();
    if (newLevel > oldLevel) {
      _onLevelUp(newLevel);
    }
  }

  void _onLevelUp(int newLevel) {
    // Seviye atladiginda yeni acilan avatarlar kontrol edilir
    // UI tarafinda dinlenecek
    if (newLevel >= 10) {
      PlayGamesService().unlockAchievement(PlayGamesService.seviye10);
    }
  }

  void addGems(int amount) {
    addDiamond(amount);
  }

  // Lig ve skor
  Future<void> addWeeklyScore(int score) async {
    _user.weeklyScore += score;
    notifyListeners();
    _saveUser();
    // Supabase'e de gönder
    await _supabase.addWeeklyScore(score);
  }

  void resetWeeklyScore() {
    _user.weeklyScore = 0;
    notifyListeners();
    _saveUser();
  }

  // Oyun bittiğinde çağrılır: XP'yi haftalık skora ekle + istatistik güncelle
  Future<void> onGameCompleted({required int xpEarned, required bool won}) async {
    await addWeeklyScore(xpEarned);
    await _supabase.updateGameStats(won: won);
    // Profil senkronizasyonu
    await _supabase.syncProfile(
      avatarId: _user.currentAvatar ?? 'sevimli_kitap_kurdu',
      level: _user.level,
      displayName: _user.displayName,
      currentLeague: _user.currentLeague,
    );
  }

  // ========== UCRETSIZ OYUN REKLAMI (3/gun) ==========

  bool canWatchFreeGameAd() {
    _user.resetDailyFreeGameAdCount();
    return _user.canWatchFreeGameAd();
  }

  int get remainingFreeGameAds => _user.remainingFreeGameAds;

  Future<bool> watchFreeGameAd() async {
    _user.resetDailyFreeGameAdCount();
    if (!_user.canWatchFreeGameAd()) return false;

    // Reklam API burada cagrilacak
    _user.dailyFreeGameAdCount++;
    _user.lastFreeGameAdDate = DateTime.now();
    notifyListeners();
    await _saveUser();
    return true;
  }

  // ========== GUNLUK HEDIYE KUTUSU (reklamli, 1/gun) ==========

  bool canClaimGiftBox() {
    return _user.canClaimGiftBox();
  }

  Future<bool> claimDailyGiftBox() async {
    if (!_user.canClaimGiftBox()) return false;

    // Reklam API burada cagrilacak
    _user.lastGiftBoxDate = DateTime.now();
    addGold(40);
    addDiamond(2);
    notifyListeners();
    await _saveUser();
    return true;
  }

  // ========== UCRETSIZ IPUCU ==========

  bool get hasFreeHint => _user.freeHints > 0;

  void useFreeHint() {
    if (_user.freeHints > 0) {
      _user.freeHints--;
      notifyListeners();
      _saveUser();
    }
  }

  // Günün kelimesi metodları
  void completeDailyWord(bool won) {
    _user.resetDailyWordStatus();

    if (!won) {
      _user.dailyWordStreak = 0;
      _user.lastDailyWordDate = DateTime.now();
      _user.completedDailyWordToday = true;
      notifyListeners();
      _saveUser();
      return;
    }

    // Kazandıysa
    _user.dailyWordStreak++;
    _user.lastDailyWordDate = DateTime.now();
    _user.completedDailyWordToday = true;

    // Günün kelimesi ödülü: +100 altın
    addGold(100);

    // 7 gün streak bonusu
    if (_user.dailyWordStreak >= 7) {
      addGold(300); // Bonus
      PlayGamesService().unlockAchievement(PlayGamesService.gunlukAliskanlik);
      _user.dailyWordStreak = 0; // Reset
    }

    notifyListeners();
    _saveUser();
  }

  bool canPlayDailyWord() {
    _user.resetDailyWordStatus();
    return _user.canPlayDailyWord();
  }

  // VIP özellikleri
  int getMaxDailyHints() {
    return _user.isVip ? 4 : 3; // VIP +1 ipucu
  }

  bool canClaimDailyVipBonus() {
    if (!_user.isVip) return false;
    final now = DateTime.now();
    if (_user.lastVipBonusDate == null) return true;
    return now.day != _user.lastVipBonusDate!.day ||
        now.month != _user.lastVipBonusDate!.month ||
        now.year != _user.lastVipBonusDate!.year;
  }

  Future<bool> claimDailyVipBonus() async {
    if (!canClaimDailyVipBonus()) return false;

    // VIP günlük bonus: +50 altın
    addGold(50);
    _user.lastVipBonusDate = DateTime.now();
    notifyListeners();
    await _saveUser();
    return true;
  }

  bool canPurchaseAvatar(Avatar avatar) {
    return canBuyAvatar(avatar);
  }

  // ========== GÜNLÜK GİRİŞ BONUSU ==========

  static const List<int> _dailyLoginGold = [10, 15, 20, 30, 40, 50, 60];

  bool _isSameDay(DateTime? a, DateTime b) {
    if (a == null) return false;
    return a.day == b.day && a.month == b.month && a.year == b.year;
  }

  bool _isYesterday(DateTime? a, DateTime b) {
    if (a == null) return false;
    final yesterday = b.subtract(const Duration(days: 1));
    return a.day == yesterday.day && a.month == yesterday.month && a.year == yesterday.year;
  }

  bool canClaimDailyLogin() {
    final now = DateTime.now();
    return !_isSameDay(_user.lastLoginDate, now);
  }

  int get currentLoginDay {
    final now = DateTime.now();
    // Streak devam ediyor mu kontrol et
    if (_user.lastLoginDate == null) return 1;
    if (_isSameDay(_user.lastLoginDate, now)) {
      // Bugün zaten giriş yapılmış, mevcut streak gününü göster
      return ((_user.loginStreak - 1) % 7) + 1;
    }
    if (_isYesterday(_user.lastLoginDate, now)) {
      // Dün giriş yapılmış, streak devam ediyor
      return (_user.loginStreak % 7) + 1;
    }
    // Streak kırılmış
    return 1;
  }

  int get dailyLoginGoldReward {
    return _dailyLoginGold[(currentLoginDay - 1).clamp(0, 6)];
  }

  bool get isDailyLoginDay7 {
    return currentLoginDay == 7;
  }

  Future<Map<String, int>> claimDailyLogin() async {
    final now = DateTime.now();
    if (_isSameDay(_user.lastLoginDate, now)) {
      return {}; // Bugün zaten claim edilmiş
    }

    // Streak kontrolü
    if (_isYesterday(_user.lastLoginDate, now)) {
      _user.loginStreak++;
    } else {
      _user.loginStreak = 1; // Streak kırıldı, sıfırla
    }

    _user.lastLoginDate = now;

    final day = ((_user.loginStreak - 1) % 7); // 0-6 arası
    final goldReward = _dailyLoginGold[day];
    int diamondReward = 0;

    addGold(goldReward);
    addExperience(5); // Günlük giriş XP

    // 7. gün bonus: +5 elmas ve +50 XP
    if (day == 6) {
      diamondReward = 5;
      addDiamond(5);
      addExperience(50);
    }

    notifyListeners();
    await _saveUser();

    return {
      'gold': goldReward,
      'diamond': diamondReward,
      'day': day + 1,
      'xp': day == 6 ? 55 : 5,
    };
  }

  // ========== TEMA (THEME) SİSTEMİ ==========

  GameTheme? get selectedTheme {
    if (_user.currentTheme == null) return GameTheme.getById('default');
    return GameTheme.getById(_user.currentTheme!);
  }

  bool ownsTheme(String themeId) {
    return _user.ownedThemes.contains(themeId);
  }

  Future<bool> purchaseTheme(GameTheme theme) async {
    // Zaten sahipse
    if (ownsTheme(theme.id)) {
      return false;
    }

    // VIP-only theme kontrolü
    if (theme.isVipOnly && !_user.isVip) {
      return false;
    }

    // Ücretsizse direkt sahiplen
    if (theme.isFree) {
      _user.ownedThemes.add(theme.id);
      _user.currentTheme = theme.id;
      notifyListeners();
      await _saveUser();
      return true;
    }

    // Altınla satın alma
    if (theme.goldCost > 0 && _user.gold >= theme.goldCost) {
      spendGold(theme.goldCost);
      _user.ownedThemes.add(theme.id);
      _user.currentTheme = theme.id;
      notifyListeners();
      await _saveUser();
      return true;
    }

    // Elmasla satın alma
    if (theme.gemCost > 0 && _user.diamond >= theme.gemCost) {
      spendDiamond(theme.gemCost);
      _user.ownedThemes.add(theme.id);
      _user.currentTheme = theme.id;
      notifyListeners();
      await _saveUser();
      return true;
    }

    return false;
  }

  void selectTheme(String themeId) {
    if (ownsTheme(themeId)) {
      _user.currentTheme = themeId;
      notifyListeners();
      _saveUser();
    }
  }

  bool canPurchaseTheme(GameTheme theme) {
    // VIP-only theme kontrolü
    if (theme.isVipOnly && !_user.isVip) {
      return false;
    }

    // Zaten sahipse
    if (ownsTheme(theme.id)) {
      return false;
    }

    // Ücretsizse direkt alınabilir
    if (theme.isFree) {
      return true;
    }

    // Altın kontrolü
    if (theme.goldCost > 0 && _user.gold >= theme.goldCost) {
      return true;
    }

    // Elmas kontrolü
    if (theme.gemCost > 0 && _user.diamond >= theme.gemCost) {
      return true;
    }

    return false;
  }

  // ========== SES AYARLARI ==========

  bool get soundEnabled => _user.soundEnabled;
  bool get musicEnabled => _user.musicEnabled;

  void toggleSound(bool value) {
    _user.soundEnabled = value;
    notifyListeners();
    _saveUser();
  }

  void toggleMusic(bool value) {
    _user.musicEnabled = value;
    notifyListeners();
    _saveUser();
  }

  // ========== KULLANICI ADI ==========

  Future<void> updateDisplayName(String name) async {
    _user.displayName = name.trim();
    notifyListeners();
    await _saveUser();
    // Supabase'e de gönder
    await _supabase.updateDisplayName(_user.displayName!);
  }

  // ========== GOOGLE HESAP ==========

  // Google ile giris yap ve veriyi senkronize et
  Future<bool> signInWithGoogle() async {
    // Mevcut lokal veriyi yedekle
    final localData = _user.toJson();

    final success = await _supabase.signInWithGoogle();
    if (!success) return false;

    // Google kullanicisinin Supabase'de kayitli verisi var mi?
    final cloudData = await _supabase.loadUserData();

    if (cloudData != null) {
      // Eski kullanici geri donmus (reinstall) — Supabase'den yukle
      _user = User.fromJson(cloudData);
      _ensureFreeAvatars();
      _ensureFreeThemes();
    } else {
      // Ilk kez Google bagliyor — lokal veriyi Supabase'e kaydet
      await _supabase.saveUserData(localData);
    }

    notifyListeners();
    await _saveUser();
    await _syncToSupabase();

    return true;
  }

  // Hesaptan cikis yap — lokal veriyi temizle
  Future<void> signOutGoogle() async {
    await _supabase.signOut();
    // Lokal kullanici verisini sifirla
    _user = User();
    _ensureFreeAvatars();
    _ensureFreeThemes();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user');
    notifyListeners();
  }

  // ========== BİLDİRİM AYARLARI ==========

  bool get notificationsEnabled => _user.notificationsEnabled;

  Future<void> toggleNotifications(bool value) async {
    _user.notificationsEnabled = value;
    if (value) {
      await NotificationService().scheduleDailyNotifications();
    } else {
      await NotificationService().cancelAllNotifications();
    }
    notifyListeners();
    _saveUser();
  }
}
