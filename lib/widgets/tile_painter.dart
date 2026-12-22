import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../game/themes.dart';

/// Draws a single 3D glossy beveled Egyptian mosaic tile.
void drawMosaicTile(
  Canvas canvas,
  Rect rect,
  TilePalette palette, {
  double opacity = 1.0,
  double radiusFactor = 0.20,
  bool isHighlighted = false,
  bool drawShadow = true,
  bool isGhost = false,
}) {
  final r = min(rect.width, rect.height) * radiusFactor;
  final rrect = RRect.fromRectAndRadius(rect, Radius.circular(r));

  if (drawShadow && !isGhost) {
    final shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.34 * opacity)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.5);
    canvas.drawRRect(rrect.shift(const Offset(0, 2.2)), shadowPaint);
  }

  // Highlight glow when this tile participates in an upcoming line clear
  if (isHighlighted) {
    final glowPaint = Paint()
      ..color = palette.glow.withValues(alpha: 0.65 * opacity)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    canvas.drawRRect(rrect.inflate(1.5), glowPaint);
  }

  // Main dark beveled base (creates juicy 3D bottom lip)
  final basePaint = Paint()
    ..color = palette.dark.withValues(alpha: opacity);
  canvas.drawRRect(rrect, basePaint);

  // Raised top face shifted slightly upward for tactile depth
  final lip = max(1.8, rect.height * 0.085);
  final faceRect = Rect.fromLTRB(
    rect.left + rect.width * 0.03,
    rect.top + rect.height * 0.02,
    rect.right - rect.width * 0.03,
    rect.bottom - lip,
  );
  final faceRRect = RRect.fromRectAndRadius(faceRect, Radius.circular(r * 0.85));

  final facePaint = Paint()
    ..shader = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        palette.light.withValues(alpha: opacity),
        palette.base.withValues(alpha: opacity),
        palette.dark.withValues(alpha: opacity * 0.96),
      ],
      stops: const [0.0, 0.52, 1.0],
    ).createShader(faceRect);
  canvas.drawRRect(faceRRect, facePaint);

  // Inner subtle Egyptian mosaic diamond/star inlay
  if (!isGhost && rect.width >= 16) {
    final cx = faceRect.center.dx;
    final cy = faceRect.center.dy;
    final d = min(faceRect.width, faceRect.height) * 0.28;
    final diamond = Path()
      ..moveTo(cx, cy - d)
      ..lineTo(cx + d, cy)
      ..lineTo(cx, cy + d)
      ..lineTo(cx - d, cy)
      ..close();

    canvas.drawPath(
      diamond,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.14 * opacity)
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      diamond,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.26 * opacity)
        ..style = PaintingStyle.stroke
        ..strokeWidth = max(0.8, rect.width * 0.03),
    );

    // Inner dot center jewel
    canvas.drawCircle(
      Offset(cx, cy),
      max(1.2, d * 0.24),
      Paint()..color = palette.light.withValues(alpha: 0.45 * opacity),
    );
  }

  // Glossy specular top highlight arc
  if (!isGhost) {
    final glossRect = Rect.fromLTWH(
      faceRect.left + faceRect.width * 0.10,
      faceRect.top + faceRect.height * 0.08,
      faceRect.width * 0.80,
      faceRect.height * 0.30,
    );
    final glossPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.white.withValues(alpha: 0.48 * opacity),
          Colors.white.withValues(alpha: 0.02 * opacity),
        ],
      ).createShader(glossRect);
    canvas.drawRRect(
      RRect.fromRectAndRadius(glossRect, Radius.circular(r * 0.6)),
      glossPaint,
    );
  }

  // Crisp outer rim stroke
  canvas.drawRRect(
    faceRRect,
    Paint()
      ..color = (isHighlighted ? Colors.white : Colors.white)
          .withValues(alpha: (isHighlighted ? 0.85 : 0.24) * opacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = isHighlighted ? 1.8 : 0.9,
  );
}
