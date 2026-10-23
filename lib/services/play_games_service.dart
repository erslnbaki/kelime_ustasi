import 'package:games_services/games_services.dart';

class PlayGamesService {
  static final PlayGamesService _instance = PlayGamesService._internal();
  factory PlayGamesService() => _instance;
  PlayGamesService._internal();

  bool _isSignedIn = false;
  bool get isSignedIn => _isSignedIn;

  // Başarım ID'leri — Play Console'da oluşturulduktan sonra gerçek ID'ler konacak
  static const String hosGeldin = 'CgkI_PLACEHOLDER_hos_geldin';
  static const String ilkZafer = 'CgkI_PLACEHOLDER_ilk_zafer';
  static const String hizliBaslangic = 'CgkI_PLACEHOLDER_hizli_baslangic';
  static const String mukemmelTahmin = 'CgkI_PLACEHOLDER_mukemmel_tahmin';
  static const String kelimeAvcisi = 'CgkI_PLACEHOLDER_kelime_avcisi';
  static const String kelimeUstasi = 'CgkI_PLACEHOLDER_kelime_ustasi';
  static const String kelimeEfsanesi = 'CgkI_PLACEHOLDER_kelime_efsanesi';
  static const String gunlukAliskanlik = 'CgkI_PLACEHOLDER_gunluk_aliskanlik';
  static const String ligYukselisi = 'CgkI_PLACEHOLDER_lig_yukselisi';
  static const String elmasLig = 'CgkI_PLACEHOLDER_elmas_lig';
  static const String koleksiyoncu = 'CgkI_PLACEHOLDER_koleksiyoncu';
  static const String seviye10 = 'CgkI_PLACEHOLDER_seviye_10';

  Future<void> initialize() async {
    try {
      await GamesServices.signIn();
      _isSignedIn = await GamesServices.isSignedIn;
    } catch (e) {
      print('Play Games giriş hatası: $e');
      _isSignedIn = false;
    }
  }

  Future<void> unlockAchievement(String androidId) async {
    if (!_isSignedIn) return;
    try {
      await GamesServices.unlock(
        achievement: Achievement(androidID: androidId, iOSID: ''),
      );
    } catch (e) {
      print('Başarım açma hatası: $e');
    }
  }

  Future<void> incrementAchievement(String androidId, int steps) async {
    if (!_isSignedIn) return;
    try {
      await GamesServices.increment(
        achievement: Achievement(androidID: androidId, iOSID: '', steps: steps),
      );
    } catch (e) {
      print('Başarım artırma hatası: $e');
    }
  }

  Future<void> showAchievements() async {
    if (!_isSignedIn) {
      // Giriş yapmamışsa tekrar dene
      await initialize();
      if (!_isSignedIn) return;
    }
    try {
      await GamesServices.showAchievements();
    } catch (e) {
      print('Başarım ekranı hatası: $e');
    }
  }
}
