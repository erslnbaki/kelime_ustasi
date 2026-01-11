import 'package:flutter/foundation.dart';
import '../models/game.dart';
import '../services/word_service.dart';

class GameProvider with ChangeNotifier {
  Game? _currentGame;
  final WordService _wordService = WordService();

  Game? get currentGame => _currentGame;
  bool get hasActiveGame => _currentGame != null;

  Future<void> startNewGame(int wordLength) async {
    final word = await _wordService.getRandomWord(wordLength);
    _currentGame = Game(
      targetWord: word,
      wordLength: wordLength,
    );

    // İlk harfi açık olarak ayarla (ilk tahmin)
    final firstLetter = word[0].toUpperCase();
    _currentGame!.keyboardStatus[firstLetter] = LetterStatus.correct;

    notifyListeners();
  }

  void makeGuess(String word) {
    if (_currentGame == null || _currentGame!.isComplete) return;

    _currentGame!.addGuess(word);
    notifyListeners();
  }

  void useHint() {
    if (_currentGame == null || _currentGame!.isComplete) return;

    // Henüz açılmamış rastgele bir harfi aç
    final targetWord = _currentGame!.targetWord.toUpperCase();
    final revealedPositions = <int>[];

    // Zaten doğru tahmin edilmiş pozisyonları bul
    for (final guess in _currentGame!.guesses) {
      for (int i = 0; i < guess.letters.length; i++) {
        if (guess.letters[i].status == LetterStatus.correct) {
          revealedPositions.add(i);
        }
      }
    }

    // İlk harf zaten açık
    if (!revealedPositions.contains(0)) {
      revealedPositions.add(0);
    }

    // Açılabilecek pozisyonları bul
    final availablePositions = <int>[];
    for (int i = 0; i < _currentGame!.wordLength; i++) {
      if (!revealedPositions.contains(i)) {
        availablePositions.add(i);
      }
    }

    if (availablePositions.isNotEmpty) {
      // Rastgele bir pozisyon seç ve harfi göster
      availablePositions.shuffle();
      final positionToReveal = availablePositions.first;
      final letterToReveal = targetWord[positionToReveal];

      _currentGame!.keyboardStatus[letterToReveal] = LetterStatus.correct;
      _currentGame!.hintsUsed++;

      notifyListeners();
    }
  }

  int getHintCost() {
    return _currentGame?.getHintCost() ?? 50;
  }

  void endGame() {
    _currentGame = null;
    notifyListeners();
  }

  String getFirstLetter() {
    if (_currentGame == null) return '';
    return _currentGame!.targetWord[0].toUpperCase();
  }

  List<int> getRevealedPositions() {
    if (_currentGame == null) return [0];

    final revealed = <int>[0]; // İlk harf her zaman açık

    for (final guess in _currentGame!.guesses) {
      for (int i = 0; i < guess.letters.length; i++) {
        if (guess.letters[i].status == LetterStatus.correct &&
            !revealed.contains(i)) {
          revealed.add(i);
        }
      }
    }

    return revealed;
  }
}
