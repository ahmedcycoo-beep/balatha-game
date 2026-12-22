import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../game/sound_service.dart';
import '../game/storage_service.dart';
import 'home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    required this.storage,
    required this.sound,
  });

  final StorageService storage;
  final SoundService sound;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  static const Color _bgExact = Color(0xFF0C1620);
  static const Color _goldLight = Color(0xFFFFEBA8);
  static const Color _goldMid = Color(0xFFFFC845);
  static const Color _goldDeep = Color(0xFFC88A1E);

  late final AnimationController _ctrl;
  Timer? _navTimer;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..forward();

    // Soft golden reveal chime shortly after opening
    Future<void>.delayed(const Duration(milliseconds: 350), () {
      if (mounted && !_navigated) {
        widget.sound.coin();
      }
    });

    _navTimer = Timer(const Duration(milliseconds: 2700), _goHome);
  }

  @override
  void dispose() {
    _navTimer?.cancel();
    _ctrl.dispose();
    super.dispose();
  }

  void _goHome() {
    if (_navigated || !mounted) return;
    _navigated = true;
    _navTimer?.cancel();
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 520),
        pageBuilder: (_, _, _) => HomeScreen(
          storage: widget.storage,
          sound: widget.sound,
        ),
        transitionsBuilder: (_, anim, _, child) => FadeTransition(
          opacity: CurvedAnimation(parent: anim, curve: Curves.easeInOut),
          child: child,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _goHome,
      child: Scaffold(
        backgroundColor: _bgExact,
        body: AnimatedBuilder(
          animation: _ctrl,
          builder: (context, _) {
            final t = _ctrl.value;

            final logoFade = CurvedAnimation(
              parent: _ctrl,
              curve: const Interval(0.0, 0.36, curve: Curves.easeOut),
            ).value;
            final logoScale = 0.80 +
                0.20 *
                    CurvedAnimation(
                      parent: _ctrl,
                      curve: const Interval(0.0, 0.45, curve: Curves.easeOutBack),
                    ).value;

            final textFade = CurvedAnimation(
              parent: _ctrl,
              curve: const Interval(0.28, 0.62, curve: Curves.easeOut),
            ).value;
            final textSlide = 18.0 * (1.0 - textFade);

            final lineExpand = CurvedAnimation(
              parent: _ctrl,
              curve: const Interval(0.38, 0.72, curve: Curves.easeOutCubic),
            ).value;

            final shimmerPos = ((t - 0.32) / 0.50).clamp(0.0, 1.0);
            final glowPulse = 0.22 + 0.14 * sin(t * pi * 2).abs();

            return Stack(
              fit: StackFit.expand,
              children: [
                // Subtle golden ambient spotlight behind the emblem
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: const Alignment(0, -0.14),
                      radius: 0.75,
                      colors: [
                        _goldMid.withValues(alpha: glowPulse * logoFade),
                        _bgExact.withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                ),

                // Center logo lockup
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Seamless AA brushed gold pyramid-wing crest with subtle sweep
                      Opacity(
                        opacity: logoFade,
                        child: Transform.scale(
                          scale: logoScale,
                          child: SizedBox(
                            width: 210,
                            height: 210,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                ShaderMask(
                                  blendMode: BlendMode.dstIn,
                                  shaderCallback: (rect) => const RadialGradient(
                                    colors: [Colors.white, Colors.white, Colors.transparent],
                                    stops: [0.0, 0.68, 1.0],
                                  ).createShader(rect),
                                  child: Image.asset(
                                    'assets/images/ahmed_ashraf_logo.jpg',
                                    width: 210,
                                    height: 210,
                                    fit: BoxFit.contain,
                                  ),
                                ),
                                if (t > 0.32 && t < 0.85)
                                  IgnorePointer(
                                    child: ShaderMask(
                                      blendMode: BlendMode.srcATop,
                                      shaderCallback: (rect) => LinearGradient(
                                        begin: Alignment(-1.6 + shimmerPos * 3.2, -1),
                                        end: Alignment(-0.8 + shimmerPos * 3.2, 1),
                                        colors: [
                                          Colors.transparent,
                                          Colors.white.withValues(alpha: 0.32),
                                          Colors.transparent,
                                        ],
                                      ).createShader(rect),
                                      child: Container(
                                        width: 170,
                                        height: 170,
                                        color: Colors.transparent,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 6),

                      // Studio Arabic Name
                      Opacity(
                        opacity: textFade,
                        child: Transform.translate(
                          offset: Offset(0, textSlide),
                          child: Column(
                            children: [
                              ShaderMask(
                                shaderCallback: (bounds) => const LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [_goldLight, _goldMid, _goldDeep],
                                ).createShader(bounds),
                                child: const Text(
                                  'أحمد أشرف',
                                  style: TextStyle(
                                    fontFamily: 'Cairo',
                                    fontSize: 38,
                                    fontWeight: FontWeight.w900,
                                    color: Colors.white,
                                    letterSpacing: 0.5,
                                    height: 1.15,
                                  ),
                                ),
                              ),

                              const SizedBox(height: 8),

                              // Expanding luxury gold divider with center diamond
                              SizedBox(
                                width: 190 * lineExpand + 12,
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Container(
                                        height: 1.4,
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            colors: [
                                              Colors.transparent,
                                              _goldMid.withValues(alpha: 0.9),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 6),
                                      child: Transform.rotate(
                                        angle: pi / 4,
                                        child: Container(
                                          width: 6,
                                          height: 6,
                                          color: _goldLight,
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      child: Container(
                                        height: 1.4,
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            colors: [
                                              _goldMid.withValues(alpha: 0.9),
                                              Colors.transparent,
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              const SizedBox(height: 10),

                              // English studio wordmark
                              const Directionality(
                                textDirection: TextDirection.ltr,
                                child: Text(
                                  'AHMED ASHRAF',
                                  style: TextStyle(
                                    fontFamily: 'Cairo',
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 5.2,
                                    color: _goldLight,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'استوديو الألعاب • يقدّم',
                                style: TextStyle(
                                  fontFamily: 'Cairo',
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: _goldLight.withValues(alpha: 0.65),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Subtle bottom copyright tag
                Positioned(
                  bottom: 28,
                  left: 0,
                  right: 0,
                  child: Opacity(
                    opacity: (textFade * 0.55).clamp(0.0, 0.55),
                    child: const Text(
                      'اضغط للمتابعة',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: _goldLight,
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
