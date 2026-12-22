import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../game/models.dart';
import '../game/themes.dart';
import 'tile_painter.dart';

class PiecePreviewPainter extends CustomPainter {
  PiecePreviewPainter({
    required this.piece,
    required this.theme,
    required this.cellSize,
    this.opacity = 1.0,
    this.drawShadow = true,
  });

  final PieceInstance piece;
  final GameThemeData theme;
  final double cellSize;
  final double opacity;
  final bool drawShadow;

  @override
  void paint(Canvas canvas, Size size) {
    final shape = piece.shape;
    final palette = theme.tileAt(piece.colorIndex);
    final gap = cellSize * 0.08;
    final totalW = shape.cols * cellSize;
    final totalH = shape.rows * cellSize;
    final offsetX = (size.width - totalW) / 2;
    final offsetY = (size.height - totalH) / 2;

    for (final cell in shape.cells) {
      final rect = Rect.fromLTWH(
        offsetX + cell.col * cellSize + gap / 2,
        offsetY + cell.row * cellSize + gap / 2,
        cellSize - gap,
        cellSize - gap,
      );
      drawMosaicTile(
        canvas,
        rect,
        palette,
        opacity: opacity,
        drawShadow: drawShadow,
      );
    }
  }

  @override
  bool shouldRepaint(covariant PiecePreviewPainter old) =>
      old.piece.uid != piece.uid ||
      old.theme.id != theme.id ||
      old.cellSize != cellSize ||
      old.opacity != opacity;
}

class PieceTraySlot extends StatelessWidget {
  const PieceTraySlot({
    super.key,
    required this.piece,
    required this.theme,
    required this.canFit,
    required this.isDraggingThis,
    required this.onPanStart,
    required this.onPanUpdate,
    required this.onPanEnd,
    required this.onPanCancel,
  });

  final PieceInstance? piece;
  final GameThemeData theme;
  final bool canFit;
  final bool isDraggingThis;
  final GestureDragStartCallback onPanStart;
  final GestureDragUpdateCallback onPanUpdate;
  final GestureDragEndCallback onPanEnd;
  final GestureDragCancelCallback onPanCancel;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final slotW = constraints.maxWidth;
          final slotH = constraints.maxHeight;

          if (piece == null) {
            return const SizedBox.expand();
          }

          final maxDim = max(piece!.shape.cols, piece!.shape.rows);
          final fitSize = min(slotW * 0.78, slotH * 0.78) / max(maxDim, 2.6);
          final cellSize = fitSize.clamp(12.0, 26.0);

          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onPanStart: onPanStart,
            onPanUpdate: onPanUpdate,
            onPanEnd: onPanEnd,
            onPanCancel: onPanCancel,
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 140),
              opacity: isDraggingThis
                  ? 0.12
                  : canFit
                      ? 1.0
                      : 0.42,
              child: AnimatedScale(
                duration: const Duration(milliseconds: 160),
                scale: isDraggingThis ? 0.85 : 1.0,
                child: CustomPaint(
                  size: Size(slotW, slotH),
                  painter: PiecePreviewPainter(
                    piece: piece!,
                    theme: theme,
                    cellSize: cellSize,
                    opacity: 1.0,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
