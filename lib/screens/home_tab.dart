import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import '../providers/user_provider.dart';
import '../providers/game_provider.dart';
import '../widgets/framed_avatar.dart';
import 'game_mode_selection_screen.dart';
import 'game_screen.dart';
import 'settings_screen.dart';
import 'shop_screen.dart';
import '../services/ad_service.dart';

class HomeTab extends StatefulWidget {
  const HomeTab({super.key});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  BannerAd? _bannerAd;
  bool _isBannerLoaded = false;

  @override
  void initState() {
    super.initState();
    _loadBannerAd();
  }

  void _loadBannerAd() {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    if (userProvider.user.isVip) return;

    _bannerAd = AdService().createBannerAd(
      onLoaded: () {
        if (mounted) setState(() => _isBannerLoaded = true);
      },
      onFailed: () {
        if (mounted) setState(() => _isBannerLoaded = false);
      },
    );
    _bannerAd!.load();
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    final theme = Theme.of(context);
    final textColor = theme.colorScheme.onSurface;
    final secondaryTextColor = textColor.withValues(alpha: 0.6);
    final chipBg = textColor.withValues(alpha: 0.08);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              children: [
                const SizedBox(height: 16),

                // ÜST BAR: Altın, Elmas, Ayarlar
                Row(
                  children: [
                    // Logo veya başlık
                    Expanded(
                      child: Text(
                        'Kelime Ustası',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: textColor,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),

                    // Para göstergeleri
                    // Altın
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const ShopScreen(initialTab: 2),
                          ),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: chipBg,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text('🪙', style: TextStyle(fontSize: 14)),
                            const SizedBox(width: 4),
                            Text(
                              '${userProvider.user.gold}',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: textColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    // Elmas
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const ShopScreen(initialTab: 3),
                          ),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: chipBg,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text('💎', style: TextStyle(fontSize: 14)),
                            const SizedBox(width: 4),
                            Text(
                              '${userProvider.user.diamond}',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: textColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    // Ayarlar
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: chipBg,
                        shape: BoxShape.circle,
                      ),
                      child: IconButton(
                        padding: EdgeInsets.zero,
                        icon: Icon(Icons.settings_rounded, color: secondaryTextColor, size: 20),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const SettingsScreen(),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 40),

                // AVATAR
                if (userProvider.selectedAvatar != null)
                  FramedAvatar(
                    avatar: userProvider.selectedAvatar!,
                    size: 120,
                  )
                else
                  Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
                      ),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.person, size: 60, color: Colors.white),
                  ),

                const SizedBox(height: 40),

                // BÜYÜK OYNA BUTONU
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const GameModeSelectionScreen(),
                      ),
                    );
                  },
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 22),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          theme.colorScheme.primary,
                          theme.colorScheme.secondary,
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: theme.colorScheme.primary.withValues(alpha: 0.4),
                          blurRadius: 30,
                          spreadRadius: 5,
                        ),
                      ],
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.play_arrow_rounded,
                          size: 48,
                          color: Colors.white,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'OYNA',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            letterSpacing: 2,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // REKLAM İZLE + HEDİYE KUTUSU
                Row(
                  children: [
                    // Reklam izle — VIP kullanıcılara gösterilmez
                    if (!userProvider.user.isVip)
                    Expanded(
                      child: GestureDetector(
                        onTap: () async {
                                final adService = AdService();
                                if (!adService.isRewardedAdReady) {
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Reklam yükleniyor, lütfen bekleyin...'),
                                      ),
                                    );
                                  }
                                  return;
                                }
                                await adService.showRewardedAd(
                                  onRewarded: () async {
                                    final success = await userProvider.watchAd();
                                    if (success && context.mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                          content: Text('+25 altın kazandınız!'),
                                          backgroundColor: Colors.green,
                                        ),
                                      );
                                    }
                                  },
                                );
                              },
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          decoration: BoxDecoration(
                            color: textColor.withValues(alpha: 0.05),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: textColor.withValues(alpha: 0.1),
                            ),
                          ),
                          child: Column(
                            children: [
                              Icon(
                                Icons.video_library_rounded,
                                size: 24,
                                color: theme.colorScheme.primary,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Reklam İzle',
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: textColor,
                                ),
                              ),
                              Text(
                                '+25 🪙',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: secondaryTextColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    if (!userProvider.user.isVip)
                    const SizedBox(width: 12),
                    // Hediye kutusu — VIP reklamsız alır
                    Expanded(
                      child: GestureDetector(
                        onTap: userProvider.canClaimGiftBox()
                            ? () async {
                                // VIP kullanıcılar reklamsız hediye kutusu alır
                                if (userProvider.user.isVip) {
                                  final success = await userProvider.claimDailyGiftBox();
                                  if (success && context.mounted) {
                                    _showGiftBoxDialog(context);
                                  }
                                  return;
                                }
                                final adService = AdService();
                                if (!adService.isRewardedAdReady) {
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Reklam yükleniyor, lütfen bekleyin...'),
                                      ),
                                    );
                                  }
                                  return;
                                }
                                await adService.showRewardedAd(
                                  onRewarded: () async {
                                    final success = await userProvider.claimDailyGiftBox();
                                    if (success && context.mounted) {
                                      _showGiftBoxDialog(context);
                                    }
                                  },
                                );
                              }
                            : null,
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          decoration: BoxDecoration(
                            color: userProvider.canClaimGiftBox()
                                ? Colors.amber.withValues(alpha: 0.1)
                                : Colors.grey.withValues(alpha: 0.05),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: userProvider.canClaimGiftBox()
                                  ? Colors.amber.withValues(alpha: 0.3)
                                  : Colors.grey.withValues(alpha: 0.1),
                            ),
                          ),
                          child: Column(
                            children: [
                              Icon(
                                Icons.card_giftcard_rounded,
                                size: 24,
                                color: userProvider.canClaimGiftBox()
                                    ? Colors.amber
                                    : Colors.grey,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Hediye Kutusu',
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: userProvider.canClaimGiftBox()
                                      ? textColor
                                      : Colors.grey,
                                ),
                              ),
                              Text(
                                userProvider.canClaimGiftBox()
                                    ? '+40 🪙 +2 💎'
                                    : '✓ Alındı',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: userProvider.canClaimGiftBox()
                                      ? Colors.amber.shade700
                                      : Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // GÜNÜN KELİMESİ
                GestureDetector(
                  onTap: userProvider.canPlayDailyWord()
                      ? () => _startDailyWord(context)
                      : null,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: userProvider.canPlayDailyWord()
                          ? textColor.withValues(alpha: 0.05)
                          : Colors.grey.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: userProvider.canPlayDailyWord()
                            ? textColor.withValues(alpha: 0.1)
                            : Colors.grey.withValues(alpha: 0.1),
                        width: 1,
                      ),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.calendar_today_rounded,
                              size: 18,
                              color: userProvider.canPlayDailyWord()
                                  ? secondaryTextColor
                                  : Colors.grey,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Günün Kelimesi',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 14,
                                color: userProvider.canPlayDailyWord()
                                    ? secondaryTextColor
                                    : Colors.grey,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // 5 harf göster
                            for (var i = 0; i < 5; i++)
                              Container(
                                width: 32,
                                height: 40,
                                margin: const EdgeInsets.symmetric(horizontal: 2),
                                decoration: BoxDecoration(
                                  color: userProvider.canPlayDailyWord()
                                      ? theme.colorScheme.primary
                                      : Colors.grey,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: const Center(
                                  child: Text(
                                    '?',
                                    style: TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(
                            color: userProvider.canPlayDailyWord()
                                ? Colors.amber.withValues(alpha: 0.2)
                                : Colors.grey.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            userProvider.canPlayDailyWord()
                                ? '🎁 +100 altın • Ücretsiz • Streak: ${userProvider.user.dailyWordStreak}/7'
                                : '✓ Tamamlandı',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 12,
                              color: userProvider.canPlayDailyWord()
                                  ? Colors.amber
                                  : Colors.grey,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
            ),
            // Banner reklam — VIP kullanıcılara gösterilmez
            if (!userProvider.user.isVip && _bannerAd != null && _isBannerLoaded)
              Container(
                width: double.infinity,
                height: _bannerAd!.size.height.toDouble(),
                alignment: Alignment.center,
                child: AdWidget(ad: _bannerAd!),
              ),
          ],
        ),
      ),
    );
  }

  void _showGiftBoxDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Günlük Hediye Kutusu'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.card_giftcard, size: 64, color: Colors.amber),
            SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.monetization_on, color: Colors.amber, size: 20),
                SizedBox(width: 4),
                Text('+40 Altın', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                SizedBox(width: 16),
                Icon(Icons.diamond, color: Colors.blue, size: 20),
                SizedBox(width: 4),
                Text('+2 Elmas', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ],
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('TAMAM'),
          ),
        ],
      ),
    );
  }

  void _startDailyWord(BuildContext context) async {
    final gameProvider = Provider.of<GameProvider>(context, listen: false);

    await gameProvider.startDailyWord();

    if (context.mounted) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const GameScreen(),
        ),
      );
    }
  }
}
