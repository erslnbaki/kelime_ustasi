import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../models/game.dart';
import '../providers/game_provider.dart';
import '../providers/user_provider.dart';
import '../services/sound_service.dart';
import '../services/ad_service.dart';
import '../services/play_games_service.dart';
import 'game_screen.dart';

class GameResultScreen extends StatefulWidget {
  final Game game;

  const GameResultScreen({super.key, required this.game});

  @override
  State<GameResultScreen> createState() => _GameResultScreenState();
}

class _GameResultScreenState extends State<GameResultScreen> {
  bool _hasWatchedAd = false;
  bool _goldAdded = false;

  @override
  void initState() {
    super.initState();
    // Kazanılan altını ve XP'yi hesapla ve kullanıcıya ekle
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_goldAdded) {
        // Kazanma/kaybetme sesi
        if (widget.game.isWon) {
          SoundService().playCorrect();
        } else {
          SoundService().playWrong();
        }

        final userProvider = Provider.of<UserProvider>(context, listen: false);

        if (widget.game.isDailyWord) {
          // Günün kelimesi tamamlandı
          userProvider.completeDailyWord(widget.game.isWon);
        } else if (widget.game.isWon) {
          // Normal oyun kazanıldı
          final earnedGold = widget.game.getGoldReward();
          userProvider.addGold(earnedGold);
        }

        // XP ödülü (her zaman verilir - kazansa da kaybetse de)
        final xpReward = widget.game.getXpReward();
        userProvider.addExperience(xpReward);

        // Haftalık skoru ve Supabase istatistiklerini güncelle
        userProvider.onGameCompleted(xpEarned: xpReward, won: widget.game.isWon);

        // Lokal istatistikleri güncelle
        userProvider.incrementStatistic('games_played');
        if (widget.game.isWon) {
          userProvider.incrementStatistic('games_won');
          // Mükemmel oyun: ilk tahminde bilme
          if (widget.game.currentRow == 0) {
            userProvider.incrementStatistic('perfect_games');
          }
        }
        final guessCount = widget.game.currentRow + (widget.game.isWon ? 1 : 0);
        userProvider.updateStatistics('total_guesses', guessCount);

        // Play Games başarım tetikleyicileri
        final playGames = PlayGamesService();
        playGames.unlockAchievement(PlayGamesService.hosGeldin);
        playGames.incrementAchievement(PlayGamesService.hizliBaslangic, 1);
        if (widget.game.isWon) {
          playGames.unlockAchievement(PlayGamesService.ilkZafer);
          playGames.incrementAchievement(PlayGamesService.kelimeAvcisi, 1);
          playGames.incrementAchievement(PlayGamesService.kelimeUstasi, 1);
          playGames.incrementAchievement(PlayGamesService.kelimeEfsanesi, 1);
          if (widget.game.currentRow == 0) {
            playGames.unlockAchievement(PlayGamesService.mukemmelTahmin);
          }
        }

        setState(() {
          _goldAdded = true;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isWon = widget.game.isWon;
    final attempts = widget.game.currentRow + (isWon ? 1 : 0);

    return WillPopScope(
      onWillPop: () async => false, // Geri tuşunu devre dışı bırak
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Sonuç'),
          backgroundColor: Theme.of(context).colorScheme.primary,
          foregroundColor: Colors.white,
          automaticallyImplyLeading: false, // Geri butonunu kaldır
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Sonuç ikonu
                Icon(
                  isWon ? Icons.emoji_events : Icons.sentiment_dissatisfied,
                  size: 100,
                  color: isWon ? Colors.amber : Colors.grey,
                ),
                const SizedBox(height: 24),

                // Başlık
                Text(
                  isWon ? 'Tebrikler!' : 'Maalesef...',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 16),

                // Kelime
                Text(
                  'Kelime: ${widget.game.targetWord.toUpperCase()}',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 24),

                // İstatistikler
                if (isWon) ...[
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        children: [
                          _buildStatRow(
                            context,
                            'Tahmin Sayısı',
                            '$attempts',
                          ),
                          const Divider(),
                          _buildStatRow(
                            context,
                            'İpucu Kullanımı',
                            '${widget.game.hintsUsed}',
                          ),
                          const Divider(),
                          _buildStatRow(
                            context,
                            'Kazanılan Altın',
                            widget.game.isDailyWord
                                ? '100' // Günün kelimesi sabit ödül
                                : '${_hasWatchedAd ? widget.game.getGoldReward() * 2 : widget.game.getGoldReward()}',
                            valueColor: Colors.amber,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Reklam izle butonu - VIP'e gösterilmez, 5/gün sınırlı
                  if (!_hasWatchedAd && !widget.game.isDailyWord && !Provider.of<UserProvider>(context, listen: false).user.isVip && Provider.of<UserProvider>(context, listen: false).canWatch2xAd())
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Colors.amber.shade400, Colors.orange.shade600],
                        ),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.amber.withValues(alpha: 0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          const Icon(
                            Icons.video_library,
                            color: Colors.white,
                            size: 40,
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'REKLAM İZLE',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Altınını 2x yap! (+${widget.game.getGoldReward()}) (${Provider.of<UserProvider>(context, listen: false).getRemaining2xAds()}/5)',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 12),
                          ElevatedButton(
                            onPressed: () => _watchAdFor2xGold(context),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: Colors.orange.shade700,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 32,
                                vertical: 12,
                              ),
                            ),
                            child: const Text(
                              'İZLE VE KAZAN',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],

                // Butonlar
                const SizedBox(height: 24),
                // Günün kelimesi için "Yeni Oyun" butonu gösterme
                if (!widget.game.isDailyWord) ...[
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => _restartSameMode(context),
                      icon: const Icon(Icons.replay),
                      label: Text('Yeni Oyun (${widget.game.wordLength} HARFLİ)'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.popUntil(context, (route) => route.isFirst);
                        },
                        icon: const Icon(Icons.home),
                        label: const Text('Ana Menu'),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          final shareText = widget.game.generateShareText();
                          Share.share(shareText);
                        },
                        icon: const Icon(Icons.share),
                        label: const Text('Paylas'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _restartSameMode(BuildContext context) async {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final gameProvider = Provider.of<GameProvider>(context, listen: false);

    final cost = Game.getGameCost(widget.game.wordLength);

    if (!userProvider.canAfford(cost)) {
      _showInsufficientGoldModal(context, cost);
      return;
    }

    userProvider.spendGold(cost);
    await gameProvider.startNewGame(widget.game.wordLength);

    if (mounted) {
      // GameResult ekranını kapat ve GameScreen'e pushReplacement ile dön
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const GameScreen(),
        ),
      );
    }
  }

  void _showInsufficientGoldModal(BuildContext context, int cost) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Yetersiz Altın'),
        content: Text('Oyuna başlamak için $cost altın gerekiyor.'),
        actions: [
          TextButton(
            child: const Text('Tamam'),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  void _watchAdFor2xGold(BuildContext context) async {
    final adService = AdService();
    if (!adService.isRewardedAdReady) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Reklam yükleniyor, lütfen bekleyin...')),
        );
      }
      return;
    }

    final userProvider = Provider.of<UserProvider>(context, listen: false);

    await adService.showRewardedAd(
      onRewarded: () {
        userProvider.watch2xAd();
        final earnedGold = widget.game.getGoldReward();
        userProvider.addGold(earnedGold);

        setState(() {
          _hasWatchedAd = true;
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Tebrikler! +$earnedGold altın daha kazandınız!'),
              backgroundColor: Colors.green,
            ),
          );
        }
      },
    );
  }

  Widget _buildStatRow(
    BuildContext context,
    String label,
    String value, {
    Color? valueColor,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: valueColor,
              ),
        ),
      ],
    );
  }
}
