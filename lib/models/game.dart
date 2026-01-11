enum LetterStatus { correct, wrongPosition, notInWord, unknown }

class LetterGuess {
  final String letter;
  final LetterStatus status;

  LetterGuess({required this.letter, required this.status});
}

class WordGuess {
  final List<LetterGuess> letters;

  WordGuess({required this.letters});
}

class Game {
  final String targetWord;
  final int wordLength;
  final List<WordGuess> guesses;
  final int maxGuesses;
  final Map<String, LetterStatus> keyboardStatus;
  bool isComplete;
  bool isWon;
  int currentGuessIndex;
  int hintsUsed;

  Game({
    required this.targetWord,
    required this.wordLength,
    List<WordGuess>? guesses,
    int? maxGuesses,
    Map<String, LetterStatus>? keyboardStatus,
    this.isComplete = false,
    this.isWon = false,
    this.currentGuessIndex = 0,
    this.hintsUsed = 0,
  })  : guesses = guesses ?? [],
        maxGuesses = maxGuesses ?? wordLength,
        keyboardStatus = keyboardStatus ?? {};

  int get remainingGuesses => maxGuesses - guesses.length;

  int getGoldReward() {
    if (!isWon) return 0;

    final guessNumber = guesses.length;
    switch (wordLength) {
      case 4:
        switch (guessNumber) {
          case 1:
            return 100;
          case 2:
            return 75;
          case 3:
            return 50;
          case 4:
            return 25;
          default:
            return 0;
        }
      case 5:
        switch (guessNumber) {
          case 1:
            return 150;
          case 2:
            return 100;
          case 3:
            return 75;
          case 4:
            return 50;
          case 5:
            return 25;
          default:
            return 0;
        }
      case 6:
        switch (guessNumber) {
          case 1:
            return 200;
          case 2:
            return 150;
          case 3:
            return 100;
          case 4:
            return 75;
          case 5:
            return 50;
          case 6:
            return 25;
          default:
            return 0;
        }
      default:
        return 0;
    }
  }

  static int getGameCost(int wordLength) {
    switch (wordLength) {
      case 4:
        return 20;
      case 5:
        return 30;
      case 6:
        return 40;
      default:
        return 20;
    }
  }

  int getHintCost() {
    switch (hintsUsed) {
      case 0:
        return 50;
      case 1:
        return 100;
      case 2:
        return 200;
      default:
        return 200 * (1 << (hintsUsed - 2)); // Katlanarak artar
    }
  }

  void addGuess(String word) {
    final letters = <LetterGuess>[];
    final targetLetters = targetWord.toUpperCase().split('');
    final guessLetters = word.toUpperCase().split('');

    // İlk geçiş: Doğru pozisyondaki harfleri işaretle
    final remainingTargetLetters = List<String>.from(targetLetters);
    final letterStatuses =
        List<LetterStatus>.filled(wordLength, LetterStatus.unknown);

    for (int i = 0; i < wordLength; i++) {
      if (guessLetters[i] == targetLetters[i]) {
        letterStatuses[i] = LetterStatus.correct;
        remainingTargetLetters[i] = '';
      }
    }

    // İkinci geçiş: Yanlış pozisyondaki harfleri işaretle
    for (int i = 0; i < wordLength; i++) {
      if (letterStatuses[i] == LetterStatus.unknown) {
        if (remainingTargetLetters.contains(guessLetters[i])) {
          letterStatuses[i] = LetterStatus.wrongPosition;
          final index = remainingTargetLetters.indexOf(guessLetters[i]);
          remainingTargetLetters[index] = '';
        } else {
          letterStatuses[i] = LetterStatus.notInWord;
        }
      }
    }

    // LetterGuess nesnelerini oluştur
    for (int i = 0; i < wordLength; i++) {
      letters.add(LetterGuess(
        letter: guessLetters[i],
        status: letterStatuses[i],
      ));

      // Klavye durumunu güncelle
      final letter = guessLetters[i];
      final currentStatus = keyboardStatus[letter] ?? LetterStatus.unknown;

      // Öncelik: correct > wrongPosition > notInWord
      if (letterStatuses[i] == LetterStatus.correct ||
          (letterStatuses[i] == LetterStatus.wrongPosition &&
              currentStatus != LetterStatus.correct)) {
        keyboardStatus[letter] = letterStatuses[i];
      } else if (currentStatus == LetterStatus.unknown) {
        keyboardStatus[letter] = letterStatuses[i];
      }
    }

    guesses.add(WordGuess(letters: letters));
    currentGuessIndex++;

    // Oyun durumunu kontrol et
    if (word.toUpperCase() == targetWord.toUpperCase()) {
      isComplete = true;
      isWon = true;
    } else if (guesses.length >= maxGuesses) {
      isComplete = true;
      isWon = false;
    }
  }
}
