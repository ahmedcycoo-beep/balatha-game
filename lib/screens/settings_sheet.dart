import 'package:material_ui/material_ui.dart';

import '../game/sound_service.dart';
import '../game/storage_service.dart';
import '../game/themes.dart';

class SettingsSheet extends StatefulWidget {
  const SettingsSheet({
    super.key,
    required this.storage,
    required this.sound,
    required this.onChanged,
  });

  final StorageService storage;
  final SoundService sound;
  final VoidCallback onChanged;

  @override
  State<SettingsSheet> createState() => _SettingsSheetState();
}

class _SettingsSheetState extends State<SettingsSheet> {
  Future<void> _confirmReset() async {
    final t = GameThemes.byId(widget.storage.selectedThemeId);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: t.surface,
        title: Text(
          'مسح كل التقدّم؟',
          style: TextStyle(color: t.textPrimary, fontWeight: FontWeight.w900),
        ),
        content: Text(
          'ده هيرجّع أعلى سكور، الجنيهات، والثيمات للبداية من جديد.',
          style: TextStyle(color: t.textMuted, fontWeight: FontWeight.w600),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('إلغاء', style: TextStyle(color: t.textMuted)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFEF476F)),
            child: const Text('مسح', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await widget.storage.resetAllProgress();
      widget.sound.soundEnabled = true;
      widget.sound.hapticsEnabled = true;
      widget.onChanged();
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = GameThemes.byId(widget.storage.selectedThemeId);
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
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
              Icon(Icons.settings_rounded, color: t.accent, size: 24),
              const SizedBox(width: 8),
              Text(
                'الإعدادات',
                style: TextStyle(
                  color: t.textPrimary,
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _toggleTile(
            t,
            icon: Icons.volume_up_rounded,
            title: 'الأصوات والمؤثرات',
            value: widget.storage.soundEnabled,
            onChanged: (v) async {
              await widget.storage.setSound(v);
              widget.sound.soundEnabled = v;
              if (v) widget.sound.button();
              widget.onChanged();
              setState(() {});
            },
          ),
          const SizedBox(height: 10),
          _toggleTile(
            t,
            icon: Icons.vibration_rounded,
            title: 'الاهتزاز (Haptics)',
            value: widget.storage.hapticsEnabled,
            onChanged: (v) async {
              await widget.storage.setHaptics(v);
              widget.sound.hapticsEnabled = v;
              if (v) widget.sound.mediumHaptic();
              widget.onChanged();
              setState(() {});
            },
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: t.surface.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: t.surfaceBorder),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline_rounded, color: t.accent),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'بَلَطْها! — اسحب القطع للوحة، فجّر الصفوف والأعمدة، وابني كومبو متواصل علشان تدخل وضع «شعللها ×2»!',
                    style: TextStyle(
                      color: t.textMuted,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          TextButton.icon(
            onPressed: _confirmReset,
            icon: const Icon(Icons.delete_forever_rounded, color: Color(0xFFFF6B6B)),
            label: const Text(
              'إعادة ضبط التقدّم',
              style: TextStyle(color: Color(0xFFFF6B6B), fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }

  Widget _toggleTile(
    GameThemeData t, {
    required IconData icon,
    required String title,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: t.surfaceBorder),
      ),
      child: Row(
        children: [
          Icon(icon, color: t.accent),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                color: t.textPrimary,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Switch(
            value: value,
            activeThumbColor: t.accent,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
