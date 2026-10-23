import 'package:flutter/foundation.dart';
import '../models/game.dart';
import '../models/tile.dart';
import '../services/word_service.dart';
import '../utils/guess_checker.dart';

class GameProvider with ChangeNotifier {
  Game? _currentGame;
  final WordService _wordService = WordService();

  Game? get currentGame => _currentGame;
  bool get hasActiveGame => _currentGame != null;
  bool get isGameOver => _currentGame?.isComplete ?? false;
  bool get hasWon => _currentGame?.isWon ?? false;

  // Keyboard state
  Map<String, TileState> get keyboardStates {
    if (_currentGame == null) return {};
    return GuessChecker.getKeyboardStates(_currentGame!.board);
  }

  Future<void> startNewGame(int wordLength) async {
    final word = await _wordService.getRandomWord(wordLength);
    _currentGame = Game(
      targetWord: word,
      wordLength: wordLength,
      isDailyWord: false,
    );
    notifyListeners();
  }

  Future<void> startDailyWord() async {
    final word = await _wordService.getDailyWord(5); // Sabit 5 harf
    _currentGame = Game(
      targetWord: word,
      wordLength: 5,
      isDailyWord: true,
    );
    notifyListeners();
  }

  // Kutu seç (tıklama ile)
  void selectTile(int row, int col) {
    if (_currentGame == null || _currentGame!.isComplete) return;
    if (row != _currentGame!.currentRow) return;

    final tile = _currentGame!.board[row][col];
    if (!tile.isLocked && tile.state != TileState.correct) {
      _currentGame!.currentCol = col;
      notifyListeners();
    }
  }

  // Harf ekle
  void addLetter(String letter) {
    if (_currentGame == null || _currentGame!.isComplete) return;

    final row = _currentGame!.currentRow;
    var col = _currentGame!.currentCol;

    // Boş bir sütun bul (yeşil harfleri atla)
    while (col < _currentGame!.wordLength) {
      final tile = _currentGame!.board[row][col];
      if (!tile.isLocked && tile.state != TileState.correct && !tile.isHint) {
        tile.letter = letter.toUpperCase();
        tile.state = TileState.filled;
        _currentGame!.currentCol = col + 1;
        notifyListeners();
        return;
      }
      col++;
    }
  }

  // Harf sil
  void deleteLetter() {
    if (_currentGame == null || _currentGame!.isComplete) return;

    final row = _currentGame!.currentRow;
    var col = _currentGame!.currentCol - 1;

    // Silinebilir bir harf bul (geriye doğru ara)
    while (col >= 0) {
      final tile = _currentGame!.board[row][col];
      if (!tile.isLocked && tile.state != TileState.correct && !tile.isHint && tile.letter.isNotEmpty) {
        tile.letter = '';
        tile.state = TileState.empty;
        _currentGame!.currentCol = col;
        notifyListeners();
        return;
      }
      col--;
    }
  }

  // Tahmin yap
  Future<String?> submitGuess() async {
    if (_currentGame == null || _currentGame!.isComplete) return null;

    final row = _currentGame!.currentRow;
    final tiles = _currentGame!.board[row];

    // Satır dolu mu?
    if (!_currentGame!.isCurrentRowFull) {
      return 'Lütfen tüm harfleri doldurun!';
    }

    final guess = _currentGame!.currentGuess;

    // Wordle standardı: Tahmin kontrolü
    final states = GuessChecker.checkGuess(
      guess,
      _currentGame!.targetWord,
    );

    // State'leri tile'lara uygula
    for (int i = 0; i < tiles.length; i++) {
      tiles[i].state = states[i];
    }

    // Kazanma kontrolü
    if (guess.toUpperCase() == _currentGame!.targetWord.toUpperCase()) {
      _currentGame!.isComplete = true;
      _currentGame!.isWon = true;
    } else {
      _currentGame!.currentRow++;

      // Kaybetme kontrolü
      if (_currentGame!.currentRow >= _currentGame!.maxAttempts) {
        _currentGame!.isComplete = true;
        _currentGame!.isWon = false;
      } else {
        // Yeşil harfleri yeni satıra prefill et
        final prefills = GuessChecker.getGreenPrefills(
          _currentGame!.board,
          _currentGame!.currentRow,
        );

        // Yeşil harfleri yerleştir
        for (int i = 0; i < prefills.length; i++) {
          final tile = _currentGame!.board[_currentGame!.currentRow][i];
          if (prefills[i] != null && !tile.isLocked) {
            tile.letter = prefills[i]!;
            tile.state = TileState.correct; // Yeşil harfler correct olarak işaretle
          }
        }

        // İlk boş sütunu bul (yeşil harfleri atla)
        _currentGame!.currentCol = 0;
        for (int i = 0; i < _currentGame!.wordLength; i++) {
          final tile = _currentGame!.board[_currentGame!.currentRow][i];
          if (!tile.isLocked && tile.state != TileState.correct && tile.letter.isEmpty) {
            _currentGame!.currentCol = i;
            break;
          }
        }
      }
    }

    notifyListeners();
    return null; // Başarılı
  }

  // İpucu kullan
  void useHint() {
    if (_currentGame == null || _currentGame!.isComplete) return;

    final row = _currentGame!.currentRow;
    final targetWord = _currentGame!.targetWord.toUpperCase();

    // Boş bir pozisyon bul
    for (int col = 1; col < _currentGame!.wordLength; col++) {
      final tile = _currentGame!.board[row][col];
      if (tile.letter.isEmpty && !tile.isLocked) {
        tile.letter = targetWord[col];
        tile.state = TileState.filled;
        tile.isHint = true;
        _currentGame!.hintsUsed++;

        if (col >= _currentGame!.currentCol) {
          _currentGame!.currentCol = col + 1;
        }

        notifyListeners();
        return;
      }
    }
  }

  int getHintCost() {
    return 25; // Sabit ipucu maliyeti
  }

  void endGame() {
    _currentGame = null;
    notifyListeners();
  }
}
