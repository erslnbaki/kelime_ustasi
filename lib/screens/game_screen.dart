import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import '../providers/game_provider.dart';
import '../providers/user_provider.dart';
import '../services/sound_service.dart';
import '../services/ad_service.dart';
import '../widgets/game_board.dart';
import '../widgets/game_keyboard.dart';
import 'game_result_screen.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  BannerAd? _bannerAd;
  bool _isBannerLoaded = false;

  @override
  void initState() {
    super.initState();
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    if (!userProvider.user.isVip) {
      _bannerAd = AdService().createBannerAd(
        onLoaded: () {
          if (mounted) setState(() => _isBannerLoaded = true);
        },
        onFailed: () {
          if (mounted) setState(() => _isBannerLoaded = false);
        },
      )..load();
    }
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        final shouldPop = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Oyundan Çık?'),
            content: const Text('Oyundan çıkarsanız ilerlemeniz kaybolacak.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('İPTAL'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('ÇIK'),
              ),
            ],
          ),
        );
        return shouldPop ?? false;
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Kelime Ustası'),
          backgroundColor: Theme.of(context).colorScheme.primary,
          foregroundColor: Colors.white,
        ),
        bottomNavigationBar: (_bannerAd != null && _isBannerLoaded)
            ? SizedBox(
                width: double.infinity,
                height: _bannerAd!.size.height.toDouble(),
                child: AdWidget(ad: _bannerAd!),
              )
            : null,
        body: Consumer<GameProvider>(
          builder: (context, gameProvider, child) {
            final game = gameProvider.currentGame;
            if (game == null) {
              return const Center(child: CircularProgressIndicator());
            }

            // Oyun bittiyse sonuç ekranına yönlendir
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (game.isComplete) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (_) => GameResultScreen(game: game),
                  ),
                );
              }
            });

            return Column(
              children: [
                // Oyun tahtası
                Expanded(
                  flex: 2,
                  child: GameBoard(
                    game: game,
                    onTileSelected: (row, col) {
                      gameProvider.selectTile(row, col);
                    },
                  ),
                ),

                // İpucu butonu
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                  child: Consumer<UserProvider>(
                    builder: (context, userProvider, child) {
                      final hintCost = gameProvider.getHintCost();
                      final canAfford = userProvider.canAfford(hintCost);

                      return ElevatedButton.icon(
                        onPressed: canAfford ? () => _useHint(context, hintCost) : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.amber,
                          foregroundColor: Colors.black,
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        icon: const Icon(Icons.lightbulb, size: 24),
                        label: Text(
                          'İpucu Al ($hintCost 🪙)',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      );
                    },
                  ),
                ),

                // Klavye
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: GameKeyboard(
                      keyboardStatus: game.keyboardStatus,
                      onKeyPressed: _onKeyPressed,
                      onBackspace: _onBackspace,
                      onEnter: _onEnter,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  void _onKeyPressed(String key) {
    final gameProvider = Provider.of<GameProvider>(context, listen: false);
    gameProvider.addLetter(key);
    SoundService().playTap();
  }

  void _onBackspace() {
    final gameProvider = Provider.of<GameProvider>(context, listen: false);
    gameProvider.deleteLetter();
    SoundService().playDelete();
  }

  void _onEnter() async {
    final gameProvider = Provider.of<GameProvider>(context, listen: false);
    final game = gameProvider.currentGame;

    if (game == null) return;

    final error = await gameProvider.submitGuess();

    if (error != null && mounted) {
      SoundService().playWrong();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 2),
        ),
      );
    } else {
      // Başarılı tahmin — flip sesi
      SoundService().playFlip();
    }
  }

  void _useHint(BuildContext context, int cost) {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final gameProvider = Provider.of<GameProvider>(context, listen: false);

    if (!userProvider.canAfford(cost)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Yetersiz altın!'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('İpucu Kullan'),
        content: Text('$cost altın karşılığında bir harf açılsın mı?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('İPTAL'),
          ),
          TextButton(
            onPressed: () {
              userProvider.spendGold(cost);
              gameProvider.useHint();
              SoundService().playHint();
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('İpucu kullanıldı!'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            child: const Text('KULLAN'),
          ),
        ],
      ),
    );
  }
}
