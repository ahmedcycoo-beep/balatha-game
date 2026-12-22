import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../game/sound_service.dart';
import '../game/storage_service.dart';
import '../game/themes.dart';
import '../widgets/mosaic_background.dart';
import '../widgets/tile_painter.dart';
import 'game_screen.dart';
import 'missions_sheet.dart';
import 'settings_sheet.dart';
import 'themes_sheet.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.storage,
    required this.sound,
  });

  final StorageService storage;
  final SoundService sound;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  void _openGame() {
    widget.sound.button();
    Navigator.of(context).push(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 300),
        pageBuilder: (_, _, _) => GameScreen(
          storage: widget.storage,
          sound: widget.sound,
        ),
        transitionsBuilder: (_, anim, _, child) => FadeTransition(
          opacity: anim,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.05),
              end: Offset.zero,
            ).animate(CurvedAnimation(parent: anim, curve: Curves.easeOut)),
            child: child,
          ),
        ),
      ),
    ).then((_) => _refresh());
  }

  void _showThemes() {
    widget.sound.button();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Directionality(
        textDirection: TextDirection.rtl,
        child: ThemesSheet(
          storage: widget.storage,
          onChanged: _refresh,
          onPlayCoin: () => widget.sound.coin(),
          onPlayButton: () => widget.sound.button(),
        ),
      ),
    );
  }

  void _showMissions() {
    widget.sound.button();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Directionality(
        textDirection: TextDirection.rtl,
        child: MissionsSheet(
          storage: widget.storage,
          onChanged: _refresh,
          onPlayCoin: () => widget.sound.coin(),
        ),
      ),
    );
  }

  void _showSettings() {
    widget.sound.button();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Directionality(
        textDirection: TextDirection.rtl,
        child: SettingsSheet(
          storage: widget.storage,
          sound: widget.sound,
          onChanged: _refresh,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = GameThemes.byId(widget.storage.selectedThemeId);
    final unclaimed = widget.storage.unclaimedMissionsCount;

    return Scaffold(
      body: MosaicBackground(
        theme: t,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            child: Column(
              children: [
                // Top stats pills
                Row(
                  children: [
                    _pill(
                      t,
                      icon: Icons.emoji_events_rounded,
                      iconColor: t.accent,
                      label: '${widget.storage.highScore}',
                      onTap: _showMissions,
                    ),
                    const Spacer(),
                    _pill(
                      t,
                      icon: Icons.monetization_on_rounded,
                      iconColor: const Color(0xFFFFD54F),
                      label: '${widget.storage.coins}',
                      onTap: _showThemes,
                    ),
                  ],
                ),

                const Spacer(flex: 2),

                // Hero mascot + floating glossy mosaic blocks
                AnimatedBuilder(
                  animation: _anim,
                  builder: (context, child) {
                    final floatY = sin(_anim.value * pi) * -7.0;
                    return SizedBox(
                      height: 235,
                      width: 280,
                      child: Stack(
                        alignment: Alignment.center,
                        clipBehavior: Clip.none,
                        children: [
                          // Floating decorative Egyptian mosaic tiles
                          Positioned(
                            top: 12 + floatY * 0.9,
                            right: 6,
                            child: Transform.rotate(
                              angle: 0.28 + sin(_anim.value * pi) * 0.08,
                              child: _FloatingTile(theme: t, colorIdx: 0, size: 42),
                            ),
                          ),
                          Positioned(
                            bottom: 18 - floatY * 0.8,
                            right: 12,
                            child: Transform.rotate(
                              angle: -0.22 - sin(_anim.value * pi) * 0.06,
                              child: _FloatingTile(theme: t, colorIdx: 2, size: 36),
                            ),
                          ),
                          Positioned(
                            top: 22 - floatY,
                            left: 8,
                            child: Transform.rotate(
                              angle: -0.30 + sin(_anim.value * pi) * 0.09,
                              child: _FloatingTile(theme: t, colorIdx: 1, size: 44),
                            ),
                          ),
                          Positioned(
                            bottom: 14 + floatY * 0.7,
                            left: 16,
                            child: Transform.rotate(
                              angle: 0.24,
                              child: _FloatingTile(theme: t, colorIdx: 4, size: 34),
                            ),
                          ),

                          // Glowing aura behind mascot
                          Container(
                            width: 204,
                            height: 204,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: RadialGradient(
                                colors: [
                                  t.accent.withValues(alpha: 0.36),
                                  Colors.transparent,
                                ],
                              ),
                            ),
                          ),

                          // Uncle Zaghloul hero portrait
                          Transform.translate(
                            offset: Offset(0, floatY * 0.55),
                            child: Container(
                              width: 178,
                              height: 178,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: t.accent,
                                  width: 4.5,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: t.accent.withValues(alpha: 0.42),
                                    blurRadius: 28,
                                    spreadRadius: 2,
                                  ),
                                  const BoxShadow(
                                    color: Colors.black54,
                                    blurRadius: 22,
                                    offset: Offset(0, 10),
                                  ),
                                ],
                              ),
                              child: ClipOval(
                                child: Image.asset(
                                  'assets/images/zaghloul_hype.jpg',
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),

                const SizedBox(height: 8),

                // Embossed Arabic Logo Title
                Stack(
                  children: [
                    Text(
                      'بَلَطْها!',
                      style: TextStyle(
                        fontSize: 56,
                        fontWeight: FontWeight.w900,
                        height: 1.05,
                        foreground: Paint()
                          ..style = PaintingStyle.stroke
                          ..strokeWidth = 10
                          ..color = const Color(0xFF1A0D00),
                      ),
                    ),
                    ShaderMask(
                      shaderCallback: (bounds) => LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.white,
                          t.accentSoft,
                          t.accent,
                          const Color(0xFFD97706),
                        ],
                      ).createShader(bounds),
                      child: const Text(
                        'بَلَطْها!',
                        style: TextStyle(
                          fontSize: 56,
                          fontWeight: FontWeight.w900,
                          height: 1.05,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                  decoration: BoxDecoration(
                    color: t.surface.withValues(alpha: 0.8),
                    borderRadius: BorderRadius.circular(99),
                    border: Border.all(color: t.accent.withValues(alpha: 0.45)),
                  ),
                  child: Text(
                    'فجّر البلوكات مع عم زغلول',
                    style: TextStyle(
                      color: t.accentSoft,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),

                const Spacer(flex: 2),

                // Primary pulsing PLAY button
                AnimatedBuilder(
                  animation: _anim,
                  builder: (context, child) {
                    final s = 1.0 + sin(_anim.value * 2 * pi) * 0.025;
                    return Transform.scale(scale: s, child: child);
                  },
                  child: SizedBox(
                    width: double.infinity,
                    height: 64,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            t.accentSoft,
                            t.accent,
                            const Color(0xFFD97706),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: Colors.white.withValues(alpha: 0.7), width: 2),
                        boxShadow: [
                          BoxShadow(
                            color: t.accent.withValues(alpha: 0.45),
                            blurRadius: 20,
                            offset: const Offset(0, 6),
                          ),
                          const BoxShadow(
                            color: Color(0xFF7A3E00),
                            offset: Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(22),
                          onTap: _openGame,
                          child: const Center(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.play_arrow_rounded, color: Color(0xFF231200), size: 36),
                                SizedBox(width: 6),
                                Text(
                                  'ابدأ اللعب',
                                  style: TextStyle(
                                    color: Color(0xFF231200),
                                    fontSize: 24,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 18),

                // Bottom secondary actions row
                Row(
                  children: [
                    Expanded(
                      child: _actionButton(
                        t,
                        icon: Icons.palette_rounded,
                        label: 'الثيمات',
                        onTap: _showThemes,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _actionButton(
                        t,
                        icon: Icons.emoji_events_rounded,
                        label: 'المهمات',
                        badgeCount: unclaimed,
                        onTap: _showMissions,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _actionButton(
                        t,
                        icon: Icons.settings_rounded,
                        label: 'الإعدادات',
                        onTap: _showSettings,
                      ),
                    ),
                  ],
                ),

                const Spacer(flex: 1),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.auto_awesome_rounded,
                      size: 13,
                      color: t.accent.withValues(alpha: 0.72),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      'صنع بواسطة أحمد أشرف',
                      style: TextStyle(
                        color: t.textMuted.withValues(alpha: 0.78),
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _pill(
    GameThemeData t, {
    required IconData icon,
    required Color iconColor,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(99),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
        decoration: BoxDecoration(
          color: t.surface.withValues(alpha: 0.90),
          borderRadius: BorderRadius.circular(99),
          border: Border.all(color: t.surfaceBorder, width: 1.5),
          boxShadow: const [
            BoxShadow(color: Colors.black38, blurRadius: 8, offset: Offset(0, 3)),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: iconColor, size: 20),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: t.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _actionButton(
    GameThemeData t, {
    required IconData icon,
    required String label,
    int badgeCount = 0,
    required VoidCallback onTap,
  }) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: t.surface.withValues(alpha: 0.88),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: t.surfaceBorder, width: 1.4),
              boxShadow: const [
                BoxShadow(color: Colors.black26, blurRadius: 8, offset: Offset(0, 3)),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, color: t.accent, size: 24),
                const SizedBox(height: 3),
                Text(
                  label,
                  style: TextStyle(
                    color: t.textPrimary,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ),
        if (badgeCount > 0)
          Positioned(
            top: -5,
            left: -5,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: const Color(0xFFEF476F),
                borderRadius: BorderRadius.circular(99),
                border: Border.all(color: Colors.white, width: 1.5),
              ),
              child: Text(
                '$badgeCount',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _FloatingTile extends StatelessWidget {
  const _FloatingTile({
    required this.theme,
    required this.colorIdx,
    required this.size,
  });

  final GameThemeData theme;
  final int colorIdx;
  final double size;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _SingleTilePainter(palette: theme.tileAt(colorIdx)),
    );
  }
}

class _SingleTilePainter extends CustomPainter {
  _SingleTilePainter({required this.palette});
  final TilePalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    drawMosaicTile(canvas, Offset.zero & size, palette, drawShadow: true);
  }

  @override
  bool shouldRepaint(covariant _SingleTilePainter old) => old.palette != palette;
}
