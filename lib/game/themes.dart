import 'package:material_ui/material_ui.dart';

class TilePalette {
  const TilePalette({
    required this.base,
    required this.light,
    required this.dark,
    required this.glow,
  });

  final Color base;
  final Color light;
  final Color dark;
  final Color glow;
}

class GameThemeData {
  const GameThemeData({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.cost,
    required this.bgTop,
    required this.bgBottom,
    required this.accent,
    required this.accentSoft,
    required this.boardFrame,
    required this.boardBg,
    required this.slotBg,
    required this.slotBorder,
    required this.surface,
    required this.surfaceBorder,
    required this.textPrimary,
    required this.textMuted,
    required this.rosetteColor,
    required this.tiles,
  });

  final String id;
  final String name;
  final String subtitle;
  final int cost;
  final Color bgTop;
  final Color bgBottom;
  final Color accent;
  final Color accentSoft;
  final Color boardFrame;
  final Color boardBg;
  final Color slotBg;
  final Color slotBorder;
  final Color surface;
  final Color surfaceBorder;
  final Color textPrimary;
  final Color textMuted;
  final Color rosetteColor;
  final List<TilePalette> tiles;

  TilePalette tileAt(int index) => tiles[index % tiles.length];
}

class GameThemes {
  static const List<GameThemeData> all = [
    GameThemeData(
      id: 'nile_night',
      name: 'ليل النيل',
      subtitle: 'كحلي النيل مع ذهب الفوانيس',
      cost: 0,
      bgTop: Color(0xFF0E2636),
      bgBottom: Color(0xFF07121C),
      accent: Color(0xFFFFC845),
      accentSoft: Color(0xFFFFE596),
      boardFrame: Color(0xFF1F495E),
      boardBg: Color(0xFF0B1A26),
      slotBg: Color(0xFF122737),
      slotBorder: Color(0xFF1E3C52),
      surface: Color(0xFF132C3D),
      surfaceBorder: Color(0xFF28526B),
      textPrimary: Color(0xFFFFF8E8),
      textMuted: Color(0xFF9AC0D4),
      rosetteColor: Color(0xFF26A69A),
      tiles: [
        TilePalette(
          base: Color(0xFF14B8A6),
          light: Color(0xFF5EEAD4),
          dark: Color(0xFF0B6F65),
          glow: Color(0xFF2DD4BF),
        ),
        TilePalette(
          base: Color(0xFFF59E0B),
          light: Color(0xFFFDE68A),
          dark: Color(0xFF9A5B04),
          glow: Color(0xFFFBBF24),
        ),
        TilePalette(
          base: Color(0xFFEF476F),
          light: Color(0xFFFF96AE),
          dark: Color(0xFF991D3D),
          glow: Color(0xFFFF5C82),
        ),
        TilePalette(
          base: Color(0xFF3B82F6),
          light: Color(0xFF93C5FD),
          dark: Color(0xFF1D4ED8),
          glow: Color(0xFF60A5FA),
        ),
        TilePalette(
          base: Color(0xFF22C55E),
          light: Color(0xFF86EFAC),
          dark: Color(0xFF15803D),
          glow: Color(0xFF4ADE80),
        ),
        TilePalette(
          base: Color(0xFFA855F7),
          light: Color(0xFFD8B4FE),
          dark: Color(0xFF6B21A8),
          glow: Color(0xFFC084FC),
        ),
        TilePalette(
          base: Color(0xFFFF7A30),
          light: Color(0xFFFFB88A),
          dark: Color(0xFFB3430B),
          glow: Color(0xFFFF9352),
        ),
      ],
    ),
    GameThemeData(
      id: 'pharaoh_gold',
      name: 'سحر الفراعنة',
      subtitle: 'ذهب المعابد واللازورد الملكي',
      cost: 150,
      bgTop: Color(0xFF2B1C0E),
      bgBottom: Color(0xFF120B05),
      accent: Color(0xFFFFD15C),
      accentSoft: Color(0xFFFFEBB0),
      boardFrame: Color(0xFF6B481F),
      boardBg: Color(0xFF1A1109),
      slotBg: Color(0xFF26190D),
      slotBorder: Color(0xFF4A3319),
      surface: Color(0xFF2E1F11),
      surfaceBorder: Color(0xFF7D5726),
      textPrimary: Color(0xFFFFF5DC),
      textMuted: Color(0xFFD3B486),
      rosetteColor: Color(0xFFFFB830),
      tiles: [
        TilePalette(
          base: Color(0xFFF5B700),
          light: Color(0xFFFFE885),
          dark: Color(0xFF996E00),
          glow: Color(0xFFFFD036),
        ),
        TilePalette(
          base: Color(0xFF1E6091),
          light: Color(0xFF6BB5E8),
          dark: Color(0xFF0E3452),
          glow: Color(0xFF3A86C4),
        ),
        TilePalette(
          base: Color(0xFF00A896),
          light: Color(0xFF6BE8D9),
          dark: Color(0xFF006156),
          glow: Color(0xFF1CCCB9),
        ),
        TilePalette(
          base: Color(0xFFD6452C),
          light: Color(0xFFFF9680),
          dark: Color(0xFF8A2210),
          glow: Color(0xFFF06046),
        ),
        TilePalette(
          base: Color(0xFFE07A22),
          light: Color(0xFFFFBD82),
          dark: Color(0xFF8F4509),
          glow: Color(0xFFF79843),
        ),
        TilePalette(
          base: Color(0xFF8B5CF6),
          light: Color(0xFFC4B5FD),
          dark: Color(0xFF5228B8),
          glow: Color(0xFFA78BFA),
        ),
        TilePalette(
          base: Color(0xFF16A34A),
          light: Color(0xFF86EFAC),
          dark: Color(0xFF0F6B30),
          glow: Color(0xFF34D399),
        ),
      ],
    ),
    GameThemeData(
      id: 'khan_khalili',
      name: 'خان الخليلي',
      subtitle: 'ألوان الفوانيس والزجاج المعشّق',
      cost: 280,
      bgTop: Color(0xFF351326),
      bgBottom: Color(0xFF150712),
      accent: Color(0xFFFFB74D),
      accentSoft: Color(0xFFFFE0A3),
      boardFrame: Color(0xFF6E2B4A),
      boardBg: Color(0xFF1E0B16),
      slotBg: Color(0xFF2B1120),
      slotBorder: Color(0xFF54223B),
      surface: Color(0xFF331426),
      surfaceBorder: Color(0xFF84365C),
      textPrimary: Color(0xFFFFF3EB),
      textMuted: Color(0xFFD8A8BC),
      rosetteColor: Color(0xFFFF9800),
      tiles: [
        TilePalette(
          base: Color(0xFFE11D48),
          light: Color(0xFFFF86A0),
          dark: Color(0xFF8F0E2B),
          glow: Color(0xFFF43F5E),
        ),
        TilePalette(
          base: Color(0xFFFF9F1C),
          light: Color(0xFFFFD38C),
          dark: Color(0xFFA86100),
          glow: Color(0xFFFFB74D),
        ),
        TilePalette(
          base: Color(0xFF00B4D8),
          light: Color(0xFF90E0EF),
          dark: Color(0xFF006D85),
          glow: Color(0xFF48CAE4),
        ),
        TilePalette(
          base: Color(0xFF10B981),
          light: Color(0xFF6EE7B7),
          dark: Color(0xFF065F46),
          glow: Color(0xFF34D399),
        ),
        TilePalette(
          base: Color(0xFFC026D3),
          light: Color(0xFFF0ABFC),
          dark: Color(0xFF701A75),
          glow: Color(0xFFE879F9),
        ),
        TilePalette(
          base: Color(0xFFFACC15),
          light: Color(0xFFFEF08A),
          dark: Color(0xFFA16207),
          glow: Color(0xFFFDE047),
        ),
        TilePalette(
          base: Color(0xFFFB7185),
          light: Color(0xFFFECDD3),
          dark: Color(0xFF9F1239),
          glow: Color(0xFFFDA4AF),
        ),
      ],
    ),
    GameThemeData(
      id: 'alexandria',
      name: 'إسكندرية',
      subtitle: 'هوا البحر والفيروز الصافي',
      cost: 400,
      bgTop: Color(0xFF0B4A6E),
      bgBottom: Color(0xFF05243A),
      accent: Color(0xFFFFCF56),
      accentSoft: Color(0xFFFFEBA8),
      boardFrame: Color(0xFF1A7AA3),
      boardBg: Color(0xFF082D44),
      slotBg: Color(0xFF0E3F5E),
      slotBorder: Color(0xFF21668E),
      surface: Color(0xFF10496B),
      surfaceBorder: Color(0xFF2F88B8),
      textPrimary: Color(0xFFF4FDFF),
      textMuted: Color(0xFFA1D4EB),
      rosetteColor: Color(0xFF4DD0E1),
      tiles: [
        TilePalette(
          base: Color(0xFF06B6D4),
          light: Color(0xFF67E8F9),
          dark: Color(0xFF0E7490),
          glow: Color(0xFF22D3EE),
        ),
        TilePalette(
          base: Color(0xFFFF6B6B),
          light: Color(0xFFFFB2B2),
          dark: Color(0xFFB33232),
          glow: Color(0xFFFF8787),
        ),
        TilePalette(
          base: Color(0xFFFFBE0B),
          light: Color(0xFFFFE388),
          dark: Color(0xFFAA7C00),
          glow: Color(0xFFFFD24D),
        ),
        TilePalette(
          base: Color(0xFF2EC4B6),
          light: Color(0xFF8BF0E5),
          dark: Color(0xFF167B71),
          glow: Color(0xFF4FD6C9),
        ),
        TilePalette(
          base: Color(0xFF4361EE),
          light: Color(0xFF98AAFF),
          dark: Color(0xFF2136A3),
          glow: Color(0xFF647EFF),
        ),
        TilePalette(
          base: Color(0xFF4ADE80),
          light: Color(0xFFBBF7D0),
          dark: Color(0xFF15803D),
          glow: Color(0xFF86EFAC),
        ),
        TilePalette(
          base: Color(0xFFFF924C),
          light: Color(0xFFFFC9A6),
          dark: Color(0xFFB55112),
          glow: Color(0xFFFFAA73),
        ),
      ],
    ),
  ];

  static GameThemeData byId(String id) {
    return all.firstWhere((t) => t.id == id, orElse: () => all.first);
  }
}
