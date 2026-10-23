import 'tile.dart';
import '../utils/guess_checker.dart';

class Game {
  final String targetWord;
  final int wordLength;
  final List<List<Tile>> board;
  final int maxAttempts;
  int currentRow;
  int currentCol;
  bool isComplete;
  bool isWon;
  int hintsUsed;
  final bool isDailyWord;

  Game({
    required this.targetWord,
    required this.wordLength,
    List<List<Tile>>? board,
    int? maxAttempts,
    this.currentRow = 0,
    this.currentCol = 1, // İlk harf kilitli, 2. sütundan başla
    this.isComplete = false,
    this.isWon = false,
    this.hintsUsed = 0,
    this.isDailyWord = false,
  }) : maxAttempts = maxAttempts ?? wordLength,
       board = board ?? _createBoard(wordLength, maxAttempts ?? wordLength, targetWord);

  // Board oluştur
  static List<List<Tile>> _createBoard(
    int wordLength,
    int maxAttempts,
    String targetWord,
  ) {
    final board = List.generate(
      maxAttempts,
      (row) => List.generate(
        wordLength,
        (col) => Tile(
          row: row,
          col: col,
          isLocked: (col == 0), // TÜM satırlarda ilk harf kilitli
        ),
      ),
    );

    // TÜM satırlarda ilk harfi kilitle ve ekle
    for (int row = 0; row < maxAttempts; row++) {
      if (board[row].isNotEmpty) {
        board[row][0].letter = targetWord[0].toUpperCase();
        board[row][0].state = TileState.locked;
        board[row][0].isLocked = true;
      }
    }

    return board;
  }

  // Mevcut satırdaki tahmin
  String get currentGuess {
    return board[currentRow].map((t) => t.letter).join('');
  }

  // Mevcut satır tam dolu mu?
  bool get isCurrentRowFull {
    return board[currentRow].every((tile) => tile.letter.isNotEmpty);
  }

  // Kalan tahmin sayısı
  int get remainingAttempts => maxAttempts - currentRow;

  // Klavye durumlarını hesapla
  Map<String, TileState> get keyboardStatus {
    return GuessChecker.getKeyboardStates(board);
  }

  // Altın ödülü hesapla
  // Formül: kazanç = giriş_ücreti × çarpan
  // çarpan = kalan_hak × 0.5
  // kalan_hak = toplam_hak - tahmin_sırası + 1
  int getGoldReward() {
    if (!isWon) return 0;

    final gameCost = getGameCost(wordLength);
    final guessNumber = currentRow + 1;
    final totalAttempts = wordLength; // tahmin hakkı = harf sayısı
    final remainingGuesses = totalAttempts - guessNumber + 1;
    final multiplier = remainingGuesses * 0.5;

    return (gameCost * multiplier).round();
  }

  // XP ödülü hesapla
  // Taban XP: 4 harf=10, 5 harf=15, 6 harf=20 (bilse de bilmese de)
  // Bonus: 1. tahmin=+25, 2. tahmin=+15, 3. tahmin=+10
  int getXpReward() {
    // Taban XP (her zaman verilir)
    int baseXp;
    switch (wordLength) {
      case 4:
        baseXp = 10;
        break;
      case 5:
        baseXp = 15;
        break;
      case 6:
        baseXp = 20;
        break;
      default:
        baseXp = 10;
    }

    if (!isWon) return baseXp;

    // Tahmin sırası bonusu
    final guessNumber = currentRow + 1;
    int bonus = 0;
    if (guessNumber == 1) {
      bonus = 25;
    } else if (guessNumber == 2) {
      bonus = 15;
    } else if (guessNumber == 3) {
      bonus = 10;
    }

    return baseXp + bonus;
  }

  // Wordle tarzi paylasim metni olustur
  String generateShareText() {
    final buffer = StringBuffer();

    if (isDailyWord) {
      buffer.writeln('Kelime Ustasi - Gunun Kelimesi');
    } else {
      buffer.writeln('Kelime Ustasi - $wordLength Harfli');
    }

    if (isWon) {
      buffer.writeln('${currentRow + 1}/$maxAttempts');
    } else {
      buffer.writeln('X/$maxAttempts');
    }

    buffer.writeln();

    final rowCount = isWon ? currentRow + 1 : maxAttempts;
    for (int r = 0; r < rowCount; r++) {
      for (int c = 0; c < wordLength; c++) {
        final tile = board[r][c];
        switch (tile.state) {
          case TileState.correct:
          case TileState.locked:
            buffer.write('\u{1F7E9}');
            break;
          case TileState.present:
            buffer.write('\u{1F7E8}');
            break;
          case TileState.absent:
            buffer.write('\u{2B1B}');
            break;
          default:
            buffer.write('\u{2B1C}');
        }
      }
      buffer.writeln();
    }

    buffer.writeln();
    buffer.write('Sen de oyna! #KelimeUstasi');

    return buffer.toString();
  }

  // Oyun baslangic ucreti: harf sayisi x 10
  static int getGameCost(int wordLength) {
    return wordLength * 10;
  }

  // JSON serialization
  Map<String, dynamic> toJson() {
    return {
      'targetWord': targetWord,
      'wordLength': wordLength,
      'board': board.map((row) => row.map((t) => t.toJson()).toList()).toList(),
      'maxAttempts': maxAttempts,
      'currentRow': currentRow,
      'currentCol': currentCol,
      'isComplete': isComplete,
      'isWon': isWon,
      'hintsUsed': hintsUsed,
      'isDailyWord': isDailyWord,
    };
  }

  factory Game.fromJson(Map<String, dynamic> json) {
    final board = (json['board'] as List)
        .map((row) => (row as List).map((t) => Tile.fromJson(t)).toList())
        .toList()
        .cast<List<Tile>>();

    return Game(
      targetWord: json['targetWord'],
      wordLength: json['wordLength'],
      board: board,
      maxAttempts: json['maxAttempts'],
      currentRow: json['currentRow'] ?? 0,
      currentCol: json['currentCol'] ?? 1,
      isComplete: json['isComplete'] ?? false,
      isWon: json['isWon'] ?? false,
      hintsUsed: json['hintsUsed'] ?? 0,
      isDailyWord: json['isDailyWord'] ?? false,
    );
  }
}
