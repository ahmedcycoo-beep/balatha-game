import 'package:material_ui/material_ui.dart';

import '../game/models.dart';
import '../game/storage_service.dart';
import '../game/themes.dart';

class MissionsSheet extends StatefulWidget {
  const MissionsSheet({
    super.key,
    required this.storage,
    required this.onChanged,
    required this.onPlayCoin,
  });

  final StorageService storage;
  final VoidCallback onChanged;
  final VoidCallback onPlayCoin;

  @override
  State<MissionsSheet> createState() => _MissionsSheetState();
}

class _MissionsSheetState extends State<MissionsSheet> {
  Future<void> _claim(DailyMission m) async {
    final ok = await widget.storage.claimMission(m);
    if (ok) {
      widget.onPlayCoin();
      widget.onChanged();
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = GameThemes.byId(widget.storage.selectedThemeId);

    return Container(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 22),
      decoration: BoxDecoration(
        color: t.bgTop,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        border: Border(top: BorderSide(color: t.accent.withValues(alpha: 0.6), width: 2)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 44,
            height: 4,
            decoration: BoxDecoration(
              color: t.textMuted.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(99),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Icon(Icons.emoji_events_rounded, color: t.accent, size: 24),
              const SizedBox(width: 8),
              Text(
                'مهمات اليوم وإحصائياتك',
                style: TextStyle(
                  color: t.textPrimary,
                  fontSize: 19,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Quick stats strip
          Row(
            children: [
              _statBox(t, 'أعلى سكور', '${widget.storage.highScore}'),
              const SizedBox(width: 8),
              _statBox(t, 'صفوف اتفجرت', '${widget.storage.totalLines}'),
              const SizedBox(width: 8),
              _statBox(t, 'أكبر كومبو', '×${widget.storage.maxCombo}'),
            ],
          ),
          const SizedBox(height: 14),
          Flexible(
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: widget.storage.missions.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final m = widget.storage.missions[index];
                final ready = m.isCompleted && !m.claimed;
                return Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: t.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: ready ? t.accent : t.surfaceBorder,
                      width: ready ? 2.0 : 1.1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              m.title,
                              style: TextStyle(
                                color: t.textPrimary,
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 6),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(99),
                              child: LinearProgressIndicator(
                                value: m.ratio,
                                minHeight: 7,
                                backgroundColor: t.boardBg,
                                valueColor: AlwaysStoppedAnimation(
                                  m.isCompleted ? const Color(0xFF4ADE80) : t.accent,
                                ),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${m.progress} / ${m.target}',
                              style: TextStyle(
                                color: t.textMuted,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      if (m.claimed)
                        const Icon(Icons.check_circle_rounded, color: Color(0xFF4ADE80), size: 28)
                      else if (ready)
                        ElevatedButton(
                          onPressed: () => _claim(m),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: t.accent,
                            foregroundColor: const Color(0xFF211200),
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: Text(
                            'استلم +${m.reward}',
                            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12),
                          ),
                        )
                      else
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                          decoration: BoxDecoration(
                            color: t.boardBg,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.monetization_on_rounded, color: t.accent, size: 15),
                              const SizedBox(width: 3),
                              Text(
                                '+${m.reward}',
                                style: TextStyle(
                                  color: t.accentSoft,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _statBox(GameThemeData t, String label, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
        decoration: BoxDecoration(
          color: t.boardBg.withValues(alpha: 0.7),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: t.surfaceBorder.withValues(alpha: 0.7)),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                color: t.accent,
                fontSize: 17,
                fontWeight: FontWeight.w900,
              ),
            ),
            Text(
              label,
              style: TextStyle(
                color: t.textMuted,
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
