import 'package:google_mobile_ads/google_mobile_ads.dart';

class AdService {
  static final AdService _instance = AdService._internal();
  factory AdService() => _instance;
  AdService._internal();

  static const String _rewardedAdUnitId = 'ca-app-pub-7761905529681805/5440679573';
  static const String _bannerAdUnitId = 'ca-app-pub-7761905529681805/8660952862';

  // Kendi cihazlarımız: hep test reklamı alır, AdMob hesabı askıya alınmaz.
  // Yeni cihaz kimliği logcat'te "setTestDeviceIds" satırında yazar.
  static const List<String> _testDeviceIds = [
    '736F486F21C18B259AABB4D2C7BA419D', // telefon (Xiaomi 23013PC75G)
  ];

  RewardedAd? _rewardedAd;
  bool _isLoading = false;

  Future<void> initialize() async {
    await MobileAds.instance.updateRequestConfiguration(
      // PG: yetişkin/erotik reklamlar gelmez (panel ayarından bağımsız)
      RequestConfiguration(
        testDeviceIds: _testDeviceIds,
        maxAdContentRating: MaxAdContentRating.pg,
      ),
    );
    await MobileAds.instance.initialize();
    loadRewardedAd();
  }

  // Banner reklam oluştur
  BannerAd createBannerAd({Function? onLoaded, Function? onFailed}) {
    return BannerAd(
      adUnitId: _bannerAdUnitId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          onLoaded?.call();
        },
        onAdFailedToLoad: (ad, error) {
          ad.dispose();
          onFailed?.call();
        },
      ),
    );
  }

  void loadRewardedAd() {
    if (_rewardedAd != null || _isLoading) return;
    _isLoading = true;

    RewardedAd.load(
      adUnitId: _rewardedAdUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _rewardedAd = ad;
          _isLoading = false;
        },
        onAdFailedToLoad: (error) {
          _rewardedAd = null;
          _isLoading = false;
          // 30 saniye sonra tekrar dene
          Future.delayed(const Duration(seconds: 30), loadRewardedAd);
        },
      ),
    );
  }

  bool get isRewardedAdReady => _rewardedAd != null;

  /// Ödüllü reklam göster. Kullanıcı reklamı tamamlarsa [onRewarded] çağrılır.
  /// Başarılı ise true, reklam hazır değilse false döner.
  Future<bool> showRewardedAd({required Function onRewarded}) async {
    if (_rewardedAd == null) {
      loadRewardedAd();
      return false;
    }

    final ad = _rewardedAd;
    _rewardedAd = null;

    bool rewarded = false;

    ad!.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        loadRewardedAd();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();
        loadRewardedAd();
      },
    );

    await ad.show(
      onUserEarnedReward: (ad, reward) {
        rewarded = true;
        onRewarded();
      },
    );

    return rewarded;
  }
}
