import '../models/tile.dart';

class GuessChecker {
  /// Wordle standardında tahmin kontrolü
  /// Önce tüm correct'leri işaretle, sonra present'leri işaretle
  static List<TileState> checkGuess(String guess, String target) {
    guess = guess.toUpperCase();
    target = target.toUpperCase();

    final result = List<TileState>.filled(guess.length, TileState.absent);
    final targetChars = target.split('');
    final guessChars = guess.split('');

    // 1. Adım: Correct (yeşil) harfleri işaretle
    for (int i = 0; i < guess.length; i++) {
      if (guessChars[i] == targetChars[i]) {
        result[i] = TileState.correct;
        targetChars[i] = '#'; // İşaretlenmiş olarak işaretle
      }
    }

    // 2. Adım: Present (sarı) harfleri işaretle
    for (int i = 0; i < guess.length; i++) {
      if (result[i] == TileState.correct) continue;

      final guessChar = guessChars[i];
      final targetIndex = targetChars.indexOf(guessChar);

      if (targetIndex != -1) {
        result[i] = TileState.present;
        targetChars[targetIndex] = '#'; // İşaretlenmiş olarak işaretle
      }
    }

    return result;
  }

  /// Yeşil harfleri yeni satıra prefill et
  static List<String?> getGreenPrefills(
    List<List<Tile>> board,
    int currentRow,
  ) {
    if (currentRow == 0) return [];

    final result = List<String?>.filled(board[0].length, null);

    // Önceki satırlardan yeşil harfleri topla
    for (int prevRow = 0; prevRow < currentRow; prevRow++) {
      for (int col = 0; col < board[prevRow].length; col++) {
        final tile = board[prevRow][col];
        if (tile.state == TileState.correct) {
          result[col] = tile.letter;
        }
      }
    }

    return result;
  }

  /// Keyboard için harf durumlarını hesapla
  static Map<String, TileState> getKeyboardStates(List<List<Tile>> board) {
    final states = <String, TileState>{};

    for (final row in board) {
      for (final tile in row) {
        if (tile.letter.isEmpty) continue;

        final currentState = states[tile.letter];

        // En iyi durumu kaydet (correct > present > absent)
        if (tile.state == TileState.correct) {
          states[tile.letter] = TileState.correct;
        } else if (tile.state == TileState.present &&
                   currentState != TileState.correct) {
          states[tile.letter] = TileState.present;
        } else if (tile.state == TileState.absent &&
                   currentState == null) {
          states[tile.letter] = TileState.absent;
        }
      }
    }

    return states;
  }
}
