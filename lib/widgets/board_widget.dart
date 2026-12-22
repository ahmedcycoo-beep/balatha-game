import 'package:material_ui/material_ui.dart';

import '../game/game_engine.dart';
import '../game/models.dart';
import '../game/themes.dart';
import 'tile_painter.dart';

class BoardWidget extends StatelessWidget {
  const BoardWidget({
    super.key,
    required this.board,
    required this.theme,
    required this.boardKey,
    this.ghostPiece,
    this.ghostRow,
    this.ghostCol,
    this.clearPreview,
    this.activePowerUp,
    this.hoveredPowerRow,
    this.hoveredPowerCol,
    this.isFever = false,
    this.pulseValue = 0.0,
    this.onCellTap,
  });

  final List<List<int>> board;
  final GameThemeData theme;
  final GlobalKey boardKey;
  final PieceInstance? ghostPiece;
  final int? ghostRow;
  final int? ghostCol;
  final ClearPreview? clearPreview;
  final PowerUpType? activePowerUp;
  final int? hoveredPowerRow;
  final int? hoveredPowerCol;
  final bool isFever;
  final double pulseValue;
  final void Function(int row, int col)? onCellTap;

  @override
  Widget build(BuildContext context) {
    final borderColor = activePowerUp != null
        ? const Color(0xFFFF6E40)
        : isFever
            ? const Color(0xFFFFD54F)
            : theme.boardFrame;

    return AspectRatio(
      aspectRatio: 1,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: theme.boardBg.withValues(alpha: 0.94),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: borderColor,
            width: (isFever || activePowerUp != null) ? 3.0 : 2.4,
          ),
          boxShadow: [
            BoxShadow(
              color: (isFever
                      ? const Color(0xFFFFB300)
                      : activePowerUp != null
                          ? const Color(0xFFFF5722)
                          : theme.accent)
                  .withValues(alpha: (isFever || activePowerUp != null) ? 0.34 : 0.14),
              blurRadius: (isFever || activePowerUp != null) ? 24 : 18,
              spreadRadius: isFever ? 2 : 0,
            ),
            const BoxShadow(
              color: Colors.black54,
              blurRadius: 18,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final side = constraints.maxWidth;
            final cellSize = side / GameEngine.size;

            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapUp: activePowerUp == null
                  ? null
                  : (details) {
                      final col = (details.localPosition.dx / cellSize).floor();
                      final row = (details.localPosition.dy / cellSize).floor();
                      if (row >= 0 &&
                          row < GameEngine.size &&
                          col >= 0 &&
                          col < GameEngine.size) {
                        onCellTap?.call(row, col);
                      }
                    },
              child: CustomPaint(
                key: boardKey,
                size: Size.square(side),
                painter: _BoardPainter(
                  board: board,
                  theme: theme,
                  ghostPiece: ghostPiece,
                  ghostRow: ghostRow,
                  ghostCol: ghostCol,
                  clearPreview: clearPreview,
                  activePowerUp: activePowerUp,
                  pulseValue: pulseValue,
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _BoardPainter extends CustomPainter {
  _BoardPainter({
    required this.board,
    required this.theme,
    this.ghostPiece,
    this.ghostRow,
    this.ghostCol,
    this.clearPreview,
    this.activePowerUp,
    required this.pulseValue,
  });

  final List<List<int>> board;
  final GameThemeData theme;
  final PieceInstance? ghostPiece;
  final int? ghostRow;
  final int? ghostCol;
  final ClearPreview? clearPreview;
  final PowerUpType? activePowerUp;
  final double pulseValue;

  @override
  void paint(Canvas canvas, Size size) {
    final cellSize = size.width / GameEngine.size;
    final gap = cellSize * 0.075;

    final previewRows = clearPreview?.rows ?? const <int>{};
    final previewCols = clearPreview?.cols ?? const <int>{};

    // Draw empty slots + subtle checkerboard texture
    for (int r = 0; r < GameEngine.size; r++) {
      for (int c = 0; c < GameEngine.size; c++) {
        final rect = Rect.fromLTWH(
          c * cellSize + gap / 2,
          r * cellSize + gap / 2,
          cellSize - gap,
          cellSize - gap,
        );
        final rrect = RRect.fromRectAndRadius(rect, Radius.circular(cellSize * 0.16));
        final checker = (r + c).isEven;
        canvas.drawRRect(
          rrect,
          Paint()
            ..color = checker
                ? theme.slotBg
                : Color.lerp(theme.slotBg, Colors.white, 0.03)!,
        );
        canvas.drawRRect(
          rrect,
          Paint()
            ..color = theme.slotBorder.withValues(alpha: 0.45)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.8,
        );
      }
    }

    // Highlight pre-clear bands
    if (previewRows.isNotEmpty || previewCols.isNotEmpty) {
      final bandPaint = Paint()
        ..color = theme.accent.withValues(alpha: 0.18 + pulseValue * 0.16);
      for (final r in previewRows) {
        final rect = Rect.fromLTWH(0, r * cellSize, size.width, cellSize);
        canvas.drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(8)), bandPaint);
      }
      for (final c in previewCols) {
        final rect = Rect.fromLTWH(c * cellSize, 0, cellSize, size.height);
        canvas.drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(8)), bandPaint);
      }
    }

    // Draw filled tiles
    for (int r = 0; r < GameEngine.size; r++) {
      for (int c = 0; c < GameEngine.size; c++) {
        final colorIdx = board[r][c];
        if (colorIdx == -1) continue;

        final rect = Rect.fromLTWH(
          c * cellSize + gap / 2,
          r * cellSize + gap / 2,
          cellSize - gap,
          cellSize - gap,
        );

        final willClear = previewRows.contains(r) || previewCols.contains(c);
        final palette = willClear && ghostPiece != null
            ? theme.tileAt(ghostPiece!.colorIndex)
            : theme.tileAt(colorIdx);

        drawMosaicTile(
          canvas,
          rect,
          palette,
          isHighlighted: willClear,
          drawShadow: true,
        );

        // Hammer/bomb target hint shimmer
        if (activePowerUp == PowerUpType.hammer) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(rect, Radius.circular(cellSize * 0.18)),
            Paint()
              ..color = const Color(0xFFFF6E40).withValues(alpha: 0.25 + pulseValue * 0.28)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2.0,
          );
        }
      }
    }

    // Row bomb targeting overlay
    if (activePowerUp == PowerUpType.rowBomb) {
      final p = Paint()
        ..color = const Color(0xFFFF6E40).withValues(alpha: 0.08 + pulseValue * 0.08);
      for (int r = 0; r < GameEngine.size; r++) {
        if (board[r].any((v) => v != -1)) {
          final rect = Rect.fromLTWH(0, r * cellSize + 1, size.width, cellSize - 2);
          canvas.drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(6)), p);
        }
      }
    }

    // Draw ghost placement preview
    if (ghostPiece != null && ghostRow != null && ghostCol != null) {
      final palette = theme.tileAt(ghostPiece!.colorIndex);
      final willClearAny = previewRows.isNotEmpty || previewCols.isNotEmpty;
      for (final cell in ghostPiece!.shape.cells) {
        final r = ghostRow! + cell.row;
        final c = ghostCol! + cell.col;
        final rect = Rect.fromLTWH(
          c * cellSize + gap / 2,
          r * cellSize + gap / 2,
          cellSize - gap,
          cellSize - gap,
        );
        drawMosaicTile(
          canvas,
          rect,
          palette,
          opacity: willClearAny ? 0.78 : 0.48,
          isHighlighted: willClearAny,
          isGhost: true,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _BoardPainter old) => true;
}
