import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/game_provider.dart';
import '../providers/user_provider.dart';
import '../models/game.dart';
import '../widgets/game_board.dart';
import '../widgets/game_keyboard.dart';
import 'game_result_screen.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  int _selectedPosition = 1; // İlk harf açık, 2. pozisyondan başla

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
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
          actions: [
            Consumer<GameProvider>(
              builder: (context, gameProvider, child) {
                final hintCost = gameProvider.getHintCost();
                return IconButton(
                  onPressed: () => _useHint(context, hintCost),
                  icon: Row(
                    children: [
                      const Icon(Icons.lightbulb_outline),
                      const SizedBox(width: 4),
                      Text(
                        '$hintCost',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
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
                    selectedPosition: _selectedPosition,
                    onPositionSelected: (position) {
                      setState(() {
                        _selectedPosition = position;
                      });
                      _focusNode.requestFocus();
                    },
                  ),
                ),

                // Klavye
                Expanded(
                  child: GameKeyboard(
                    keyboardStatus: game.keyboardStatus,
                    onKeyPressed: (key) => _onKeyPressed(key, game),
                    onBackspace: _onBackspace,
                    onEnter: () => _onEnter(game),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  void _onKeyPressed(String key, Game game) {
    if (_selectedPosition >= game.wordLength) {
      // Son pozisyondaysa enter tuşuna bas
      _onEnter(game);
      return;
    }

    setState(() {
      final currentGuess = _getCurrentGuess(game);
      final updatedGuess = currentGuess.substring(0, _selectedPosition) +
          key +
          currentGuess.substring(_selectedPosition + 1);
      _controller.text = updatedGuess;

      // Sonraki pozisyona geç
      _selectedPosition = (_selectedPosition + 1).clamp(0, game.wordLength - 1);
    });
  }

  void _onBackspace() {
    setState(() {
      final text = _controller.text;
      if (_selectedPosition > 0 && text.isNotEmpty) {
        _selectedPosition--;
        final updatedGuess = text.substring(0, _selectedPosition) +
            '_' +
            text.substring(_selectedPosition + 1);
        _controller.text = updatedGuess;
      }
    });
  }

  void _onEnter(Game game) {
    final guess = _controller.text.toUpperCase();

    // İlk harfi kontrol et
    if (guess.isEmpty || guess[0] != game.targetWord[0].toUpperCase()) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              'Kelime ${game.targetWord[0].toUpperCase()} harfi ile başlamalı!'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Kelime uzunluğunu kontrol et
    if (guess.length != game.wordLength || guess.contains('_')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lütfen tüm harfleri doldurun!'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Tahmini ekle
    final gameProvider = Provider.of<GameProvider>(context, listen: false);
    gameProvider.makeGuess(guess);

    // Yeni tahmin için sıfırla
    setState(() {
      _controller.clear();
      _selectedPosition = 1; // İlk harf açık, 2. pozisyondan başla
    });
  }

  String _getCurrentGuess(Game game) {
    final firstLetter = game.targetWord[0].toUpperCase();
    final text = _controller.text.toUpperCase();

    // Mevcut tahmini oluştur
    String guess = firstLetter;
    for (int i = 1; i < game.wordLength; i++) {
      if (i < text.length) {
        guess += text[i];
      } else {
        guess += '_';
      }
    }
    return guess;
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
