import 'package:flutter/material.dart';
import '../models/game.dart';

class GameBoard extends StatelessWidget {
  final Game game;
  final int selectedPosition;
  final Function(int) onPositionSelected;

  const GameBoard({
    super.key,
    required this.game,
    required this.selectedPosition,
    required this.onPositionSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            game.maxGuesses,
            (rowIndex) => _buildGuessRow(context, rowIndex),
          ),
        ),
      ),
    );
  }

  Widget _buildGuessRow(BuildContext context, int rowIndex) {
    final isCurrentRow = rowIndex == game.guesses.length;
    final isPastRow = rowIndex < game.guesses.length;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(
          game.wordLength,
          (colIndex) => _buildLetterBox(
            context,
            rowIndex,
            colIndex,
            isCurrentRow,
            isPastRow,
          ),
        ),
      ),
    );
  }

  Widget _buildLetterBox(
    BuildContext context,
    int rowIndex,
    int colIndex,
    bool isCurrentRow,
    bool isPastRow,
  ) {
    String letter = '';
    Color bgColor = Colors.white;
    Color borderColor = Colors.grey.shade400;
    Color textColor = Colors.black;
    bool isSelected = isCurrentRow && colIndex == selectedPosition;

    if (isPastRow) {
      // Geçmiş tahmin
      final guess = game.guesses[rowIndex];
      letter = guess.letters[colIndex].letter;

      switch (guess.letters[colIndex].status) {
        case LetterStatus.correct:
          bgColor = Colors.green;
          textColor = Colors.white;
          borderColor = Colors.green;
          break;
        case LetterStatus.wrongPosition:
          bgColor = Colors.amber;
          textColor = Colors.white;
          borderColor = Colors.amber;
          break;
        case LetterStatus.notInWord:
          bgColor = Colors.grey;
          textColor = Colors.white;
          borderColor = Colors.grey;
          break;
        default:
          break;
      }
    } else if (isCurrentRow) {
      // Mevcut tahmin satırı
      if (colIndex == 0) {
        // İlk harf her zaman açık
        letter = game.targetWord[0].toUpperCase();
        bgColor = Colors.green.shade100;
        borderColor = Colors.green;
      } else {
        // Kullanıcının girdiği harfler veya ipucu ile açılan harfler
        final revealedPositions = _getRevealedPositions();
        if (revealedPositions.contains(colIndex)) {
          letter = game.targetWord[colIndex].toUpperCase();
          bgColor = Colors.green.shade100;
          borderColor = Colors.green;
        }
      }

      if (isSelected) {
        borderColor = Theme.of(context).colorScheme.primary;
      }
    }

    return GestureDetector(
      onTap: isCurrentRow && colIndex > 0
          ? () => onPositionSelected(colIndex)
          : null,
      child: Container(
        width: 50,
        height: 50,
        margin: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: bgColor,
          border: Border.all(
            color: borderColor,
            width: isSelected ? 3 : 2,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Center(
          child: Text(
            letter,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
        ),
      ),
    );
  }

  List<int> _getRevealedPositions() {
    final revealed = <int>[0]; // İlk harf her zaman açık

    // İpucu ile açılan harfler
    for (final entry in game.keyboardStatus.entries) {
      if (entry.value == LetterStatus.correct) {
        final letter = entry.key;
        for (int i = 0; i < game.wordLength; i++) {
          if (game.targetWord[i].toUpperCase() == letter &&
              !revealed.contains(i)) {
            // Bu ipucu ile mi açıldı yoksa doğru tahmin mi kontrol et
            bool foundInGuesses = false;
            for (final guess in game.guesses) {
              if (guess.letters[i].status == LetterStatus.correct) {
                foundInGuesses = true;
                break;
              }
            }

            if (!foundInGuesses) {
              revealed.add(i);
            }
          }
        }
      }
    }

    return revealed;
  }
}
