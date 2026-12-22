import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../game/themes.dart';

class MosaicBackground extends StatefulWidget {
  const MosaicBackground({
    super.key,
    required this.theme,
    required this.child,
    this.isFever = false,
  });

  final GameThemeData theme;
  final Widget child;
  final bool isFever;

  @override
  State<MosaicBackground> createState() => _MosaicBackgroundState();
}

class _MosaicBackgroundState extends State<MosaicBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 26),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 500),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: widget.isFever
                  ? [
                      Color.lerp(widget.theme.bgTop, widget.theme.accent, 0.20)!,
                      widget.theme.bgBottom,
                    ]
                  : [widget.theme.bgTop, widget.theme.bgBottom],
            ),
          ),
        ),
        AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            return CustomPaint(
              painter: _EgyptianAmbientPainter(
                progress: _controller.value,
                theme: widget.theme,
                isFever: widget.isFever,
              ),
              size: Size.infinite,
            );
          },
        ),
        widget.child,
      ],
    );
  }
}

class _EgyptianAmbientPainter extends CustomPainter {
  _EgyptianAmbientPainter({
    required this.progress,
    required this.theme,
    required this.isFever,
  });

  final double progress;
  final GameThemeData theme;
  final bool isFever;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Warm radial lantern glow behind upper center
    final glowColor = isFever ? theme.accent : theme.rosetteColor;
    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          glowColor.withValues(alpha: isFever ? 0.24 : 0.14),
          glowColor.withValues(alpha: 0.0),
        ],
      ).createShader(
        Rect.fromCircle(
          center: Offset(w * 0.5, h * 0.20),
          radius: w * 0.85,
        ),
      );
    canvas.drawRect(Offset.zero & size, glowPaint);

    // Subtle secondary glow near bottom tray
    final bottomGlow = Paint()
      ..shader = RadialGradient(
        colors: [
          theme.accent.withValues(alpha: isFever ? 0.18 : 0.07),
          Colors.transparent,
        ],
      ).createShader(
        Rect.fromCircle(
          center: Offset(w * 0.5, h * 0.90),
          radius: w * 0.75,
        ),
      );
    canvas.drawRect(Offset.zero & size, bottomGlow);

    // Slow rotating Islamic/Egyptian 8-point mashrabiya rosette
    canvas.save();
    canvas.translate(w * 0.5, h * 0.48);
    canvas.rotate(progress * 2 * pi);
    _drawRosette(
      canvas,
      radius: max(w, h) * 0.42,
      color: (isFever ? theme.accent : theme.rosetteColor)
          .withValues(alpha: isFever ? 0.11 : 0.055),
    );
    canvas.restore();

    // Counter-rotating corner rosettes for rich depth
    canvas.save();
    canvas.translate(w * 0.08, h * 0.12);
    canvas.rotate(-progress * 2 * pi);
    _drawRosette(
      canvas,
      radius: w * 0.28,
      color: theme.accent.withValues(alpha: isFever ? 0.10 : 0.05),
    );
    canvas.restore();

    canvas.save();
    canvas.translate(w * 0.92, h * 0.86);
    canvas.rotate(-progress * 2 * pi * 0.75);
    _drawRosette(
      canvas,
      radius: w * 0.26,
      color: theme.accent.withValues(alpha: isFever ? 0.10 : 0.045),
    );
    canvas.restore();

    // Drifting golden dust motes
    final motePaint = Paint()..style = PaintingStyle.fill;
    final count = isFever ? 26 : 16;
    for (int i = 0; i < count; i++) {
      final seed = i * 37.3;
      final speed = 0.6 + (i % 4) * 0.22;
      final xFrac = ((sin(seed) * 0.5 + 0.5) +
              sin(progress * 2 * pi + seed) * 0.05) %
          1.0;
      final yFrac = (1.0 - ((progress * speed + (i / count)) % 1.0));
      final r = (1.3 + (i % 3) * 1.1) * (isFever ? 1.25 : 1.0);
      final alpha = (0.15 + 0.35 * sin(progress * 4 * pi + seed).abs()) *
          (isFever ? 1.3 : 1.0);
      motePaint.color = (i.isEven ? theme.accentSoft : theme.rosetteColor)
          .withValues(alpha: alpha.clamp(0.0, 0.75));
      canvas.drawCircle(Offset(xFrac * w, yFrac * h), r, motePaint);
    }
  }

  void _drawRosette(Canvas canvas, {required double radius, required Color color}) {
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;

    // 8-point star formed by two rotated squares
    final s = radius * 0.72;
    for (int k = 0; k < 2; k++) {
      canvas.save();
      canvas.rotate(k * pi / 4);
      canvas.drawRect(Rect.fromCenter(center: Offset.zero, width: s, height: s), stroke);
      canvas.restore();
    }

    // Concentric delicate rings
    canvas.drawCircle(Offset.zero, radius * 0.52, stroke);
    canvas.drawCircle(Offset.zero, radius * 0.76, stroke);

    // 8 radiating diamond petals
    for (int i = 0; i < 8; i++) {
      canvas.save();
      canvas.rotate(i * pi / 4);
      final path = Path()
        ..moveTo(0, -radius * 0.26)
        ..lineTo(radius * 0.12, -radius * 0.56)
        ..lineTo(0, -radius * 0.88)
        ..lineTo(-radius * 0.12, -radius * 0.56)
        ..close();
      canvas.drawPath(path, stroke);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _EgyptianAmbientPainter old) =>
      old.progress != progress || old.theme.id != theme.id || old.isFever != isFever;
}
