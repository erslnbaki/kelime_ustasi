import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';
import '../providers/game_provider.dart';
import '../models/game.dart';
import 'game_screen.dart';
import '../services/ad_service.dart';

class GameModeSelectionScreen extends StatelessWidget {
  const GameModeSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Oyun Modu Sec'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Theme.of(context).colorScheme.primary.withOpacity(0.1),
              Colors.white,
            ],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'Harf Sayisini Sec',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 40),
              _buildGameModeCard(context, 4),
              const SizedBox(height: 20),
              _buildGameModeCard(context, 5),
              const SizedBox(height: 20),
              _buildGameModeCard(context, 6),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGameModeCard(BuildContext context, int wordLength) {
    final cost = Game.getGameCost(wordLength);

    return Consumer<UserProvider>(
      builder: (context, userProvider, child) {
        final canAfford = userProvider.canAfford(cost);
        final canWatchFreeAd = userProvider.canWatchFreeGameAd();

        return Card(
          elevation: 8,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: InkWell(
            onTap: canAfford
                ? () => _startGame(context, wordLength)
                : (canWatchFreeAd && !userProvider.user.isVip
                    ? () => _showFreeGameAdDialog(context, wordLength)
                    : null),
            borderRadius: BorderRadius.circular(20),
            child: Container(
              width: 300,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: canAfford
                    ? LinearGradient(
                        colors: [
                          Theme.of(context).colorScheme.primary,
                          Theme.of(context).colorScheme.secondary,
                        ],
                      )
                    : LinearGradient(
                        colors: canWatchFreeAd
                            ? [Colors.amber.shade600, Colors.orange.shade700]
                            : [Colors.grey, Colors.grey.shade700],
                      ),
              ),
              child: Column(
                children: [
                  Text(
                    '$wordLength HARFLI',
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '$wordLength tahmin hakki',
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.white70,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.monetization_on,
                        color: Colors.amber,
                        size: 24,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '$cost',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  if (!canAfford && canWatchFreeAd) ...[
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.video_library, color: Colors.white, size: 18),
                        const SizedBox(width: 6),
                        Text(
                          'Reklam izle, oyna (${userProvider.remainingFreeGameAds} kaldi)',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ],
                  if (!canAfford && !canWatchFreeAd) ...[
                    const SizedBox(height: 12),
                    const Text(
                      'Yetersiz altin!',
                      style: TextStyle(
                        color: Colors.red,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showFreeGameAdDialog(BuildContext context, int wordLength) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reklam Izle, Oyna'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.video_library, size: 64, color: Colors.amber),
            const SizedBox(height: 16),
            Text(
              'Reklam izleyerek $wordLength harfli oyunu ucretsiz oynayabilirsin!',
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('IPTAL'),
          ),
          ElevatedButton.icon(
            onPressed: () async {
              Navigator.pop(ctx);
              await _startFreeGame(context, wordLength);
            },
            icon: const Icon(Icons.play_arrow),
            label: const Text('IZLE VE OYNA'),
          ),
        ],
      ),
    );
  }

  Future<void> _startFreeGame(BuildContext context, int wordLength) async {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final gameProvider = Provider.of<GameProvider>(context, listen: false);

    final adService = AdService();
    if (!adService.isRewardedAdReady) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Reklam yükleniyor, lütfen bekleyin...')),
        );
      }
      return;
    }

    await adService.showRewardedAd(
      onRewarded: () async {
        final success = await userProvider.watchFreeGameAd();
        if (!success) return;

        await gameProvider.startNewGame(wordLength);

        if (context.mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => const GameScreen(),
            ),
          );
        }
      },
    );
  }

  void _startGame(BuildContext context, int wordLength) async {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final gameProvider = Provider.of<GameProvider>(context, listen: false);

    final cost = Game.getGameCost(wordLength);

    if (!userProvider.canAfford(cost)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Yetersiz altin!'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    userProvider.spendGold(cost);
    await gameProvider.startNewGame(wordLength);

    if (context.mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const GameScreen(),
        ),
      );
    }
  }
}
