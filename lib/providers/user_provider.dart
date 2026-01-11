import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/user.dart';

class UserProvider with ChangeNotifier {
  User _user = User();

  User get user => _user;

  UserProvider() {
    _loadUser();
  }

  Future<void> _loadUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString('user');
    if (userJson != null) {
      _user = User.fromJson(json.decode(userJson));
      _user.resetDailyAdCount(); // Günlük reklam sayacını kontrol et
      notifyListeners();
    }
  }

  Future<void> _saveUser() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user', json.encode(_user.toJson()));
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

  // Reklam izleme
  Future<bool> watchAd() async {
    _user.resetDailyAdCount();

    if (_user.canWatchAd()) {
      // Reklam API'si burada çağrılacak
      // Şimdilik direkt ödül veriyoruz
      _user.dailyAdCount++;
      _user.lastAdWatchDate = DateTime.now();
      addGold(50);
      notifyListeners();
      await _saveUser();
      return true;
    }
    return false;
  }

  int getRemainingAds() {
    _user.resetDailyAdCount();
    return 5 - _user.dailyAdCount;
  }

  // VIP işlemleri
  void activateVip(int months) {
    final now = DateTime.now();
    if (_user.isVip &&
        _user.vipExpiryDate != null &&
        _user.vipExpiryDate!.isAfter(now)) {
      _user.vipExpiryDate =
          _user.vipExpiryDate!.add(Duration(days: 30 * months));
    } else {
      _user.vipExpiryDate = now.add(Duration(days: 30 * months));
      _user.isVip = true;
    }

    // VIP bonus
    addGold(200 * months);
    addDiamond(50 * months);

    notifyListeners();
    _saveUser();
  }

  void checkVipStatus() {
    if (_user.isVip && _user.vipExpiryDate != null) {
      if (_user.vipExpiryDate!.isBefore(DateTime.now())) {
        _user.isVip = false;
        notifyListeners();
        _saveUser();
      }
    }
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

  // Avatar ve çerçeve
  void unlockAvatar(String avatarId, int diamondCost) {
    if (_user.diamond >= diamondCost &&
        !_user.ownedAvatars.contains(avatarId)) {
      spendDiamond(diamondCost);
      _user.ownedAvatars.add(avatarId);
      notifyListeners();
      _saveUser();
    }
  }

  void unlockFrame(String frameId, int diamondCost) {
    if (_user.diamond >= diamondCost && !_user.ownedFrames.contains(frameId)) {
      spendDiamond(diamondCost);
      _user.ownedFrames.add(frameId);
      notifyListeners();
      _saveUser();
    }
  }

  void setAvatar(String avatarId) {
    if (_user.ownedAvatars.contains(avatarId)) {
      _user.currentAvatar = avatarId;
      notifyListeners();
      _saveUser();
    }
  }

  void setFrame(String frameId) {
    if (_user.ownedFrames.contains(frameId)) {
      _user.currentFrame = frameId;
      notifyListeners();
      _saveUser();
    }
  }

  // Lig ve skor
  void addWeeklyScore(int score) {
    _user.weeklyScore += score;
    notifyListeners();
    _saveUser();
  }

  void resetWeeklyScore() {
    _user.weeklyScore = 0;
    notifyListeners();
    _saveUser();
  }
}
