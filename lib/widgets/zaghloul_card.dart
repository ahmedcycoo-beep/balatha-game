import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../game/models.dart';
import '../game/themes.dart';

class ZaghloulCard extends StatefulWidget {
  const ZaghloulCard({
    super.key,
    required this.mood,
    required this.message,
    required this.theme,
    required this.comboStreak,
    required this.isFever,
    required this.messageSeq,
  });

  final ZaghloulMood mood;
  final String message;
  final GameThemeData theme;
  final int comboStreak;
  final bool isFever;
  final int messageSeq;

  @override
  State<ZaghloulCard> createState() => _ZaghloulCardState();
}

class _ZaghloulCardState extends State<ZaghloulCard>
    with TickerProviderStateMixin {
  late final AnimationController _idleCtrl;
  late final AnimationController _popCtrl;

  @override
  void initState() {
    super.initState();
    _idleCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);
    _popCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    )..forward();
  }

  @override
  void didUpdateWidget(covariant ZaghloulCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.messageSeq != widget.messageSeq || oldWidget.mood != widget.mood) {
      _popCtrl.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _idleCtrl.dispose();
    _popCtrl.dispose();
    super.dispose();
  }

  String get _assetPath {
    switch (widget.mood) {
      case ZaghloulMood.hype:
        return 'assets/images/zaghloul_hype.jpg';
      case ZaghloulMood.worried:
        return 'assets/images/zaghloul_worried.jpg';
      case ZaghloulMood.idle:
        return 'assets/images/zaghloul_idle.jpg';
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.theme;
    final borderColor = widget.isFever
        ? const Color(0xFFFFD54F)
        : widget.mood == ZaghloulMood.hype
            ? t.accent
            : widget.mood == ZaghloulMood.worried
                ? const Color(0xFFFF6B6B)
                : t.surfaceBorder;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: t.surface.withValues(alpha: 0.88),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: borderColor.withValues(alpha: widget.isFever ? 0.95 : 0.7),
          width: widget.isFever ? 2.2 : 1.4,
        ),
        boxShadow: [
          BoxShadow(
            color: (widget.isFever ? t.accent : Colors.black)
                .withValues(alpha: widget.isFever ? 0.35 : 0.28),
            blurRadius: widget.isFever ? 18 : 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Animated Uncle Zaghloul avatar
          AnimatedBuilder(
            animation: Listenable.merge([_idleCtrl, _popCtrl]),
            builder: (context, child) {
              final pop = Curves.elasticOut.transform(_popCtrl.value);
              double angle = 0;
              double dy = sin(_idleCtrl.value * pi) * -2.2;
              if (widget.mood == ZaghloulMood.worried) {
                angle = sin(_idleCtrl.value * 4 * pi) * 0.045;
              } else if (widget.mood == ZaghloulMood.hype) {
                dy = -sin(_idleCtrl.value * pi) * 4.0;
                angle = sin(_idleCtrl.value * 2 * pi) * 0.035;
              }
              final scale = 0.88 + 0.12 * pop;
              return Transform.translate(
                offset: Offset(0, dy),
                child: Transform.rotate(
                  angle: angle,
                  child: Transform.scale(
                    scale: scale,
                    child: child,
                  ),
                ),
              );
            },
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 62,
                  height: 62,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: borderColor,
                      width: 2.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: borderColor.withValues(alpha: 0.45),
                        blurRadius: 12,
                      ),
                    ],
                  ),
                  child: ClipOval(
                    child: Image.asset(
                      _assetPath,
                      fit: BoxFit.cover,
                      gaplessPlayback: true,
                    ),
                  ),
                ),
                if (widget.comboStreak >= 2)
                  Positioned(
                    bottom: -4,
                    left: -4,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: widget.isFever
                              ? const [Color(0xFFFF5722), Color(0xFFFFC107)]
                              : [t.accent, const Color(0xFFFF9100)],
                        ),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.white, width: 1.3),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black38,
                            blurRadius: 4,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Text(
                        '×${widget.comboStreak}',
                        style: const TextStyle(
                          color: Color(0xFF231300),
                          fontSize: 11,
                          fontWeight: FontWeight.w900,
                          height: 1.0,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          // Speech bubble & status
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Text(
                      'عم زغلول',
                      style: TextStyle(
                        color: t.accent,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        height: 1.1,
                      ),
                    ),
                    if (widget.isFever) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFFFF5722), Color(0xFFFFC107)],
                          ),
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: const Text(
                          '🔥 شعللها ×2',
                          style: TextStyle(
                            color: Color(0xFF1F0C00),
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 3),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  transitionBuilder: (child, anim) => FadeTransition(
                    opacity: anim,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0, 0.25),
                        end: Offset.zero,
                      ).animate(anim),
                      child: child,
                    ),
                  ),
                  child: Text(
                    widget.message,
                    key: ValueKey(widget.messageSeq),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: t.textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      height: 1.2,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
