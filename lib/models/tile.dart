enum TileState {
  empty,      // Boş kutucuk
  filled,     // Harf girildi ama henüz tahmin edilmedi
  locked,     // İlk harf (kilith)
  correct,    // Doğru pozisyonda (yeşil)
  present,    // Kelimede var ama yanlış pozisyon (sarı)
  absent,     // Kelimede yok (gri)
}

class Tile {
  String letter;
  TileState state;
  final int row;
  final int col;
  bool isLocked;   // İlk harf için
  bool isHint;     // İpucu ile mi geldi

  Tile({
    this.letter = '',
    this.state = TileState.empty,
    required this.row,
    required this.col,
    this.isLocked = false,
    this.isHint = false,
  });

  // Tile'ı kopyala
  Tile copyWith({
    String? letter,
    TileState? state,
    int? row,
    int? col,
    bool? isLocked,
    bool? isHint,
  }) {
    return Tile(
      letter: letter ?? this.letter,
      state: state ?? this.state,
      row: row ?? this.row,
      col: col ?? this.col,
      isLocked: isLocked ?? this.isLocked,
      isHint: isHint ?? this.isHint,
    );
  }

  // JSON serialization
  Map<String, dynamic> toJson() {
    return {
      'letter': letter,
      'state': state.index,
      'row': row,
      'col': col,
      'isLocked': isLocked,
      'isHint': isHint,
    };
  }

  factory Tile.fromJson(Map<String, dynamic> json) {
    return Tile(
      letter: json['letter'] ?? '',
      state: TileState.values[json['state'] ?? 0],
      row: json['row'],
      col: json['col'],
      isLocked: json['isLocked'] ?? false,
      isHint: json['isHint'] ?? false,
    );
  }
}
