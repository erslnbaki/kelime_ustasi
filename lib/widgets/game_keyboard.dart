import 'package:flutter/material.dart';
import '../models/game.dart';

class GameKeyboard extends StatelessWidget {
  final Map<String, LetterStatus> keyboardStatus;
  final Function(String) onKeyPressed;
  final VoidCallback onBackspace;
  final VoidCallback onEnter;

  const GameKeyboard({
    super.key,
    required this.keyboardStatus,
    required this.onKeyPressed,
    required this.onBackspace,
    required this.onEnter,
  });

  static const List<List<String>> _keyboardLayout = [
    ['E', 'R', 'T', 'Y', 'U', 'I', 'O', 'P', 'Ğ', 'Ü'],
    ['A', 'S', 'D', 'F', 'G', 'H', 'J', 'K', 'L', 'Ş', 'İ'],
    ['Z', 'C', 'V', 'B', 'N', 'M', 'Ö', 'Ç'],
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ..._keyboardLayout.map((row) => _buildKeyboardRow(context, row)),
          _buildBottomRow(context),
        ],
      ),
    );
  }

  Widget _buildKeyboardRow(BuildContext context, List<String> keys) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: keys.map((key) => _buildKey(context, key)).toList(),
      ),
    );
  }

  Widget _buildBottomRow(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _buildSpecialKey(
            context,
            'GERİ',
            Icons.backspace_outlined,
            onBackspace,
          ),
          const SizedBox(width: 4),
          _buildSpecialKey(
            context,
            'TAHMİN',
            Icons.check,
            onEnter,
          ),
        ],
      ),
    );
  }

  Widget _buildKey(BuildContext context, String key) {
    Color bgColor = Colors.grey.shade300;
    Color textColor = Colors.black;

    final status = keyboardStatus[key];
    if (status != null) {
      switch (status) {
        case LetterStatus.correct:
          bgColor = Colors.green;
          textColor = Colors.white;
          break;
        case LetterStatus.wrongPosition:
          bgColor = Colors.amber;
          textColor = Colors.white;
          break;
        case LetterStatus.notInWord:
          bgColor = Colors.grey;
          textColor = Colors.white;
          break;
        default:
          break;
      }
    }

    return Padding(
      padding: const EdgeInsets.all(2.0),
      child: Material(
        color: bgColor,
        borderRadius: BorderRadius.circular(4),
        child: InkWell(
          onTap: () => onKeyPressed(key),
          borderRadius: BorderRadius.circular(4),
          child: Container(
            width: 28,
            height: 40,
            alignment: Alignment.center,
            child: Text(
              key,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSpecialKey(
    BuildContext context,
    String label,
    IconData icon,
    VoidCallback onPressed,
  ) {
    return Material(
      color: Theme.of(context).colorScheme.primary,
      borderRadius: BorderRadius.circular(4),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(4),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: Colors.white, size: 18),
              const SizedBox(width: 4),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
