import 'dart:math';

import 'package:material_ui/material_ui.dart';

class _Particle {
  _Particle({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.size,
    required this.color,
    required this.rotation,
    required this.vRot,
    required this.life,
    required this.maxLife,
    required this.isStar,
  });

  double x;
  double y;
  double vx;
  double vy;
  double size;
  Color color;
  double rotation;
  double vRot;
  double life;
  double maxLife;
  bool isStar;
}

class _SweepBeam {
  _SweepBeam({
    required this.isRow,
    required this.index,
    required this.color,
    required this.life,
  });

  final bool isRow;
  final int index;
  final Color color;
  double life;
}

class _Shockwave {
  _Shockwave({
    required this.center,
    required this.color,
    required this.maxRadius,
    required this.life,
  });

  final Offset center;
  final Color color;
  final double maxRadius;
  double life;
}

class _FloatingLabel {
  _FloatingLabel({
    required this.text,
    required this.x,
    required this.y,
    required this.color,
    required this.fontSize,
    required this.life,
    required this.maxLife,
  });

  final String text;
  double x;
  double y;
  final Color color;
  final double fontSize;
  double life;
  final double maxLife;
}

class EffectsController extends ChangeNotifier {
  final List<_Particle> _particles = [];
  final List<_SweepBeam> _beams = [];
  final List<_Shockwave> _shockwaves = [];
  final List<_FloatingLabel> _labels = [];
  final Random _rng = Random();

  bool get hasActiveEffects =>
      _particles.isNotEmpty ||
      _beams.isNotEmpty ||
      _shockwaves.isNotEmpty ||
      _labels.isNotEmpty;

  void burstCell({
    required Offset center,
    required double cellSize,
    required Color color,
    required Color glowColor,
    int count = 9,
  }) {
    for (int i = 0; i < count; i++) {
      final angle = _rng.nextDouble() * 2 * pi;
      final speed = 70 + _rng.nextDouble() * 220;
      final isStar = i % 3 == 0;
      _particles.add(
        _Particle(
          x: center.dx + (_rng.nextDouble() - 0.5) * cellSize * 0.5,
          y: center.dy + (_rng.nextDouble() - 0.5) * cellSize * 0.5,
          vx: cos(angle) * speed,
          vy: sin(angle) * speed - 90,
          size: isStar ? (5 + _rng.nextDouble() * 5) : (4 + _rng.nextDouble() * 6),
          color: isStar ? glowColor : (i.isEven ? color : Colors.white),
          rotation: _rng.nextDouble() * 2 * pi,
          vRot: (_rng.nextDouble() - 0.5) * 12,
          life: 0.55 + _rng.nextDouble() * 0.35,
          maxLife: 0.90,
          isStar: isStar,
        ),
      );
    }
    notifyListeners();
  }

  void confettiBurst(Offset center, List<Color> palette, {int count = 36}) {
    for (int i = 0; i < count; i++) {
      final angle = _rng.nextDouble() * 2 * pi;
      final speed = 110 + _rng.nextDouble() * 280;
      _particles.add(
        _Particle(
          x: center.dx,
          y: center.dy,
          vx: cos(angle) * speed,
          vy: sin(angle) * speed - 140,
          size: 5 + _rng.nextDouble() * 5,
          color: palette[_rng.nextInt(palette.length)],
          rotation: _rng.nextDouble() * 2 * pi,
          vRot: (_rng.nextDouble() - 0.5) * 14,
          life: 0.9 + _rng.nextDouble() * 0.5,
          maxLife: 1.4,
          isStar: i.isEven,
        ),
      );
    }
    notifyListeners();
  }

  void addBeam({required bool isRow, required int index, required Color color}) {
    _beams.add(_SweepBeam(isRow: isRow, index: index, color: color, life: 0.38));
    notifyListeners();
  }

  void addShockwave(Offset center, Color color, {double maxRadius = 150}) {
    _shockwaves.add(
      _Shockwave(
        center: center,
        color: color,
        maxRadius: maxRadius,
        life: 0.48,
      ),
    );
    notifyListeners();
  }

  void addFloatingLabel({
    required String text,
    required Offset position,
    required Color color,
    double fontSize = 26,
  }) {
    _labels.add(
      _FloatingLabel(
        text: text,
        x: position.dx,
        y: position.dy,
        color: color,
        fontSize: fontSize,
        life: 0.95,
        maxLife: 0.95,
      ),
    );
    notifyListeners();
  }

  void tick(double dt) {
    if (!hasActiveEffects) return;

    for (final p in _particles) {
      p.x += p.vx * dt;
      p.y += p.vy * dt;
      p.vy += 460 * dt; // Gravity
      p.vx *= 0.97;
      p.rotation += p.vRot * dt;
      p.life -= dt;
    }
    _particles.removeWhere((p) => p.life <= 0);

    for (final b in _beams) {
      b.life -= dt;
    }
    _beams.removeWhere((b) => b.life <= 0);

    for (final s in _shockwaves) {
      s.life -= dt;
    }
    _shockwaves.removeWhere((s) => s.life <= 0);

    for (final l in _labels) {
      l.y -= 58 * dt;
      l.life -= dt;
    }
    _labels.removeWhere((l) => l.life <= 0);

    notifyListeners();
  }

  void clear() {
    _particles.clear();
    _beams.clear();
    _shockwaves.clear();
    _labels.clear();
    notifyListeners();
  }
}

class EffectsPainter extends CustomPainter {
  EffectsPainter({
    required this.controller,
    required this.boardRect,
    required this.gridSize,
  }) : super(repaint: controller);

  final EffectsController controller;
  final Rect boardRect;
  final int gridSize;

  @override
  void paint(Canvas canvas, Size size) {
    final cell = boardRect.width / gridSize;

    // 1. Row/Column golden sweep _beams
    for (final b in controller._beams) {
      final t = (b.life / 0.38).clamp(0.0, 1.0);
      final paint = Paint()
        ..color = b.color.withValues(alpha: t * 0.72)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
      final rect = b.isRow
          ? Rect.fromLTWH(boardRect.left, boardRect.top + b.index * cell, boardRect.width, cell)
          : Rect.fromLTWH(boardRect.left + b.index * cell, boardRect.top, cell, boardRect.height);
      canvas.drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(8)), paint);

      final core = Paint()..color = Colors.white.withValues(alpha: t * 0.85);
      final coreRect = b.isRow
          ? Rect.fromLTWH(
              boardRect.left,
              boardRect.top + b.index * cell + cell * 0.34,
              boardRect.width,
              cell * 0.32,
            )
          : Rect.fromLTWH(
              boardRect.left + b.index * cell + cell * 0.34,
              boardRect.top,
              cell * 0.32,
              boardRect.height,
            );
      canvas.drawRRect(RRect.fromRectAndRadius(coreRect, const Radius.circular(6)), core);
    }

    // 2. Shockwave rings
    for (final s in controller._shockwaves) {
      final progress = 1.0 - (s.life / 0.48).clamp(0.0, 1.0);
      final radius = s.maxRadius * Curves.easeOut.transform(progress);
      final paint = Paint()
        ..color = s.color.withValues(alpha: (1.0 - progress) * 0.75)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5.0 * (1.0 - progress) + 1.0;
      canvas.drawCircle(s.center, radius, paint);
    }

    // 3. Shattering tile shards & sparkling stars
    for (final p in controller._particles) {
      final alpha = (p.life / p.maxLife).clamp(0.0, 1.0);
      final paint = Paint()..color = p.color.withValues(alpha: alpha);
      canvas.save();
      canvas.translate(p.x, p.y);
      canvas.rotate(p.rotation);
      if (p.isStar) {
        _drawStar(canvas, p.size * alpha.clamp(0.3, 1.0), paint);
      } else {
        final r = Rect.fromCenter(center: Offset.zero, width: p.size, height: p.size * 0.75);
        canvas.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(2)), paint);
      }
      canvas.restore();
    }

    // 4. Floating score / combo _labels with crisp outline
    for (final l in controller._labels) {
      final progress = 1.0 - (l.life / l.maxLife).clamp(0.0, 1.0);
      final opacity = progress < 0.7 ? 1.0 : ((1.0 - progress) / 0.3).clamp(0.0, 1.0);
      final scale = progress < 0.18
          ? (0.55 + Curves.elasticOut.transform(progress / 0.18) * 0.55)
          : 1.0;

      final strokePainter = TextPainter(
        text: TextSpan(
          text: l.text,
          style: TextStyle(
            fontFamily: 'Cairo',
            fontSize: l.fontSize,
            fontWeight: FontWeight.w900,
            foreground: Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 5
              ..color = Colors.black.withValues(alpha: 0.75 * opacity),
          ),
        ),
        textDirection: TextDirection.rtl,
      )..layout();

      final fillPainter = TextPainter(
        text: TextSpan(
          text: l.text,
          style: TextStyle(
            fontFamily: 'Cairo',
            fontSize: l.fontSize,
            fontWeight: FontWeight.w900,
            color: l.color.withValues(alpha: opacity),
          ),
        ),
        textDirection: TextDirection.rtl,
      )..layout();

      canvas.save();
      canvas.translate(l.x, l.y);
      canvas.scale(scale);
      final offset = Offset(-fillPainter.width / 2, -fillPainter.height / 2);
      strokePainter.paint(canvas, offset);
      fillPainter.paint(canvas, offset);
      canvas.restore();
    }
  }

  void _drawStar(Canvas canvas, double r, Paint paint) {
    final path = Path();
    for (int i = 0; i < 8; i++) {
      final rad = i.isEven ? r : r * 0.42;
      final a = i * pi / 4;
      final pt = Offset(cos(a) * rad, sin(a) * rad);
      if (i == 0) {
        path.moveTo(pt.dx, pt.dy);
      } else {
        path.lineTo(pt.dx, pt.dy);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant EffectsPainter old) => true;
}
