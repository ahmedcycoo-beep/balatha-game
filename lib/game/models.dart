import 'block_shapes.dart';

enum ZaghloulMood { idle, hype, worried }

enum PowerUpType { hammer, shuffle, rowBomb }

extension PowerUpMeta on PowerUpType {
  String get label {
    switch (this) {
      case PowerUpType.hammer:
        return 'شاكوش';
      case PowerUpType.shuffle:
        return 'تبديل';
      case PowerUpType.rowBomb:
        return 'صاروخ';
    }
  }

  String get hint {
    switch (this) {
      case PowerUpType.hammer:
        return 'اضغط على أي مربع لتكسيره';
      case PowerUpType.shuffle:
        return 'بدّل الـ 3 قطع فوراً';
      case PowerUpType.rowBomb:
        return 'اضغط على أي صف لتفجيره';
    }
  }

  int get cost {
    switch (this) {
      case PowerUpType.hammer:
        return 30;
      case PowerUpType.shuffle:
        return 20;
      case PowerUpType.rowBomb:
        return 45;
    }
  }
}

class PieceInstance {
  PieceInstance({
    required this.uid,
    required this.shape,
    required this.colorIndex,
  });

  final int uid;
  final BlockShape shape;
  final int colorIndex;
}

class ClearedCellInfo {
  const ClearedCellInfo({
    required this.row,
    required this.col,
    required this.colorIndex,
  });

  final int row;
  final int col;
  final int colorIndex;
}

class ClearPreview {
  const ClearPreview({
    required this.rows,
    required this.cols,
  });

  final Set<int> rows;
  final Set<int> cols;

  bool get hasClears => rows.isNotEmpty || cols.isNotEmpty;
  int get totalLines => rows.length + cols.length;
}

class PlacementResult {
  const PlacementResult({
    required this.pointsGained,
    required this.coinsGained,
    required this.clearedRows,
    required this.clearedCols,
    required this.clearedCells,
    required this.comboStreak,
    required this.isFever,
    required this.isPerfectBoard,
    required this.isNewRecord,
    required this.isGameOver,
  });

  final int pointsGained;
  final int coinsGained;
  final List<int> clearedRows;
  final List<int> clearedCols;
  final List<ClearedCellInfo> clearedCells;
  final int comboStreak;
  final bool isFever;
  final bool isPerfectBoard;
  final bool isNewRecord;
  final bool isGameOver;

  int get totalLinesCleared => clearedRows.length + clearedCols.length;
}

enum MissionKind { clearLines, reachCombo, scorePoints, playGames }

class DailyMission {
  DailyMission({
    required this.id,
    required this.title,
    required this.kind,
    required this.target,
    required this.reward,
    this.progress = 0,
    this.claimed = false,
  });

  final String id;
  final String title;
  final MissionKind kind;
  final int target;
  final int reward;
  int progress;
  bool claimed;

  bool get isCompleted => progress >= target;

  double get ratio => (progress / target).clamp(0.0, 1.0);
}
