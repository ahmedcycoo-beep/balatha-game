import 'package:material_ui/material_ui.dart';

import '../game/storage_service.dart';
import '../game/themes.dart';
import '../widgets/tile_painter.dart';

class ThemesSheet extends StatefulWidget {
  const ThemesSheet({
    super.key,
    required this.storage,
    required this.onChanged,
    required this.onPlayCoin,
    required this.onPlayButton,
  });

  final StorageService storage;
  final VoidCallback onChanged;
  final VoidCallback onPlayCoin;
  final VoidCallback onPlayButton;

  @override
  State<ThemesSheet> createState() => _ThemesSheetState();
}

class _ThemesSheetState extends State<ThemesSheet> {
  Future<void> _selectOrBuy(GameThemeData t) async {
    if (widget.storage.unlockedThemes.contains(t.id)) {
      widget.onPlayButton();
      await widget.storage.selectTheme(t.id);
      widget.onChanged();
      setState(() {});
      return;
    }

    if (widget.storage.coins < t.cost) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('محتاج جنيهات أكتر! العب وفجّر صفوف علشان تجمّع'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final ok = await widget.storage.spendCoins(t.cost);
    if (ok) {
      await widget.storage.unlockTheme(t.id);
      await widget.storage.selectTheme(t.id);
      widget.onPlayCoin();
      widget.onChanged();
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final current = GameThemes.byId(widget.storage.selectedThemeId);

    return Container(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 22),
      decoration: BoxDecoration(
        color: current.bgTop,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        border: Border(top: BorderSide(color: current.accent.withValues(alpha: 0.6), width: 2)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 44,
            height: 4,
            decoration: BoxDecoration(
              color: current.textMuted.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(99),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Icon(Icons.palette_rounded, color: current.accent, size: 24),
              const SizedBox(width: 8),
              Text(
                'الثيمات المصرية',
                style: TextStyle(
                  color: current.textPrimary,
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: current.surface,
                  borderRadius: BorderRadius.circular(99),
                  border: Border.all(color: current.accent.withValues(alpha: 0.7)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.monetization_on_rounded, color: current.accent, size: 17),
                    const SizedBox(width: 4),
                    Text(
                      '${widget.storage.coins}',
                      style: TextStyle(
                        color: current.textPrimary,
                        fontWeight: FontWeight.w900,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Flexible(
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: GameThemes.all.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final t = GameThemes.all[index];
                final unlocked = widget.storage.unlockedThemes.contains(t.id);
                final active = widget.storage.selectedThemeId == t.id;

                return InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () => _selectOrBuy(t),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [t.bgTop, t.surface],
                        begin: Alignment.topRight,
                        end: Alignment.bottomLeft,
                      ),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: active ? t.accent : t.surfaceBorder,
                        width: active ? 2.4 : 1.2,
                      ),
                    ),
                    child: Row(
                      children: [
                        // Live tile swatch preview
                        SizedBox(
                          width: 96,
                          height: 44,
                          child: CustomPaint(
                            painter: _ThemeSwatchPainter(theme: t),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                t.name,
                                style: TextStyle(
                                  color: t.textPrimary,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                t.subtitle,
                                style: TextStyle(
                                  color: t.textMuted,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        if (active)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: t.accent,
                              borderRadius: BorderRadius.circular(99),
                            ),
                            child: const Text(
                              'مُفعّل',
                              style: TextStyle(
                                color: Color(0xFF211200),
                                fontSize: 12,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          )
                        else if (unlocked)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: t.surfaceBorder.withValues(alpha: 0.7),
                              borderRadius: BorderRadius.circular(99),
                            ),
                            child: Text(
                              'اختار',
                              style: TextStyle(
                                color: t.textPrimary,
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          )
                        else
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.black38,
                              borderRadius: BorderRadius.circular(99),
                              border: Border.all(color: t.accent.withValues(alpha: 0.8)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.monetization_on_rounded, color: t.accent, size: 14),
                                const SizedBox(width: 3),
                                Text(
                                  '${t.cost}',
                                  style: TextStyle(
                                    color: t.accentSoft,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ThemeSwatchPainter extends CustomPainter {
  _ThemeSwatchPainter({required this.theme});
  final GameThemeData theme;

  @override
  void paint(Canvas canvas, Size size) {
    const count = 4;
    final w = (size.width - 12) / count;
    for (int i = 0; i < count; i++) {
      final rect = Rect.fromLTWH(i * (w + 4), (size.height - w) / 2, w, w);
      drawMosaicTile(canvas, rect, theme.tileAt(i), drawShadow: true);
    }
  }

  @override
  bool shouldRepaint(covariant _ThemeSwatchPainter old) => old.theme.id != theme.id;
}
