import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/game.dart';
import '../models/tile.dart';
import '../models/game_theme.dart';
import '../providers/theme_provider.dart';

class GameBoard extends StatelessWidget {
  final Game game;
  final Function(int row, int col)? onTileSelected;

  const GameBoard({
    super.key,
    required this.game,
    this.onTileSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: game.board.map((row) => _buildRow(context, row)).toList(),
        ),
      ),
    );
  }

  Widget _buildRow(BuildContext context, List<Tile> row) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: row.map((tile) => _buildTile(context, tile)).toList(),
      ),
    );
  }

  Widget _buildTile(BuildContext context, Tile tile) {
    // Sadece aktif satırdaki, kilitli olmayan, yeşil olmayan kutular tıklanabilir
    final bool isCurrentRow = tile.row == game.currentRow;
    final bool isClickable = isCurrentRow &&
                             !tile.isLocked &&
                             tile.state != TileState.correct;

    final bool isSelected = isCurrentRow && tile.col == game.currentCol;
    final themeProvider = Provider.of<AppThemeProvider>(context);
    final themeColors = themeProvider.colors;

    return GestureDetector(
      onTap: isClickable && onTileSelected != null
          ? () => onTileSelected!(tile.row, tile.col)
          : null,
      child: Container(
        width: 50,
        height: 50,
        margin: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: _getTileColor(tile, themeColors),
          border: Border.all(
            color: isSelected
                ? Theme.of(context).colorScheme.primary
                : _getTileBorderColor(tile, context, themeColors),
            width: isSelected ? 3 : 2,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Harf
            Text(
              tile.letter,
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: _getTextColor(tile, themeColors),
              ),
            ),
            // İpucu işareti
            if (tile.isHint)
              Positioned(
                top: 2,
                right: 2,
                child: Icon(
                  Icons.stars,
                  size: 12,
                  color: _getTextColor(tile, themeColors),
                ),
              ),
            // Kilit işareti
            if (tile.isLocked)
              Positioned(
                bottom: 2,
                right: 2,
                child: Icon(
                  Icons.lock,
                  size: 12,
                  color: _getTextColor(tile, themeColors),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Color _getTileColor(Tile tile, ThemeColors themeColors) {
    switch (tile.state) {
      case TileState.empty:
        return themeColors.tileEmptyColor;
      case TileState.filled:
        return themeColors.tileFilledColor;
      case TileState.locked:
        return Colors.green.shade100;
      case TileState.correct:
        return Colors.green;
      case TileState.present:
        return Colors.amber;
      case TileState.absent:
        return Colors.grey;
    }
  }

  Color _getTileBorderColor(Tile tile, BuildContext context, ThemeColors themeColors) {
    if (tile.state == TileState.locked) {
      return Colors.green;
    }
    if (tile.state == TileState.filled) {
      return themeColors.tileBorderColor;
    }
    if (tile.state == TileState.empty) {
      return themeColors.tileBorderColor;
    }
    return _getTileColor(tile, themeColors);
  }

  Color _getTextColor(Tile tile, ThemeColors themeColors) {
    switch (tile.state) {
      case TileState.empty:
      case TileState.filled:
        return themeColors.textColor;
      case TileState.locked:
        return Colors.green.shade900;
      case TileState.correct:
      case TileState.present:
      case TileState.absent:
        return Colors.white;
    }
  }
}
