import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';
import '../providers/game_provider.dart';
import '../models/game.dart';
import 'game_screen.dart';

class GameModeSelectionScreen extends StatelessWidget {
  const GameModeSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Oyun Modu Seç'),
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
                'Harf Sayısını Seç',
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

        return Card(
          elevation: 8,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: InkWell(
            onTap: canAfford ? () => _startGame(context, wordLength) : null,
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
                        colors: [Colors.grey, Colors.grey.shade700],
                      ),
              ),
              child: Column(
                children: [
                  Text(
                    '$wordLength HARFLİ',
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '$wordLength tahmin hakkı',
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
                  if (!canAfford) ...[
                    const SizedBox(height: 12),
                    const Text(
                      'Yetersiz altın!',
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

  void _startGame(BuildContext context, int wordLength) async {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final gameProvider = Provider.of<GameProvider>(context, listen: false);

    final cost = Game.getGameCost(wordLength);

    // Altın kontrolü
    if (!userProvider.canAfford(cost)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Yetersiz altın!'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Altını harca
    userProvider.spendGold(cost);

    // Oyunu başlat
    await gameProvider.startNewGame(wordLength);

    if (context.mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => GameScreen(),
        ),
      );
    }
  }
}
