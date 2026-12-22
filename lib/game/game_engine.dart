import 'dart:math';

import 'block_shapes.dart';
import 'models.dart';

class GameEngine {
  GameEngine({int? seed, int initialHighScore = 0})
      : _rng = Random(seed),
        highScore = initialHighScore {
    reset(highScore: initialHighScore);
  }

  static const int size = 8;

  final Random _rng;
  int _nextUid = 1;

  late List<List<int>> board;
  late List<PieceInstance?> tray;

  int score = 0;
  int highScore = 0;
  int comboStreak = 0;
  int maxCombo = 0;
  int linesCleared = 0;
  int blocksPlaced = 0;
  int coinsEarnedThisRun = 0;
  bool isGameOver = false;
  bool hasBrokenRecord = false;
  int _turnsSinceLastClear = 0;

  bool get isFever => comboStreak >= 3;

  double get fillRatio {
    int filled = 0;
    for (int r = 0; r < size; r++) {
      for (int c = 0; c < size; c++) {
        if (board[r][c] != -1) filled++;
      }
    }
    return filled / (size * size);
  }

  bool get isBoardEmpty {
    for (int r = 0; r < size; r++) {
      for (int c = 0; c < size; c++) {
        if (board[r][c] != -1) return false;
      }
    }
    return true;
  }

  void reset({int? highScore}) {
    if (highScore != null) this.highScore = highScore;
    board = List.generate(size, (_) => List.filled(size, -1));
    tray = [null, null, null];
    score = 0;
    comboStreak = 0;
    maxCombo = 0;
    linesCleared = 0;
    blocksPlaced = 0;
    coinsEarnedThisRun = 0;
    isGameOver = false;
    hasBrokenRecord = false;
    _turnsSinceLastClear = 0;
    dealNewTray();
  }

  bool canPlace(BlockShape shape, int anchorRow, int anchorCol) {
    for (final cell in shape.cells) {
      final r = anchorRow + cell.row;
      final c = anchorCol + cell.col;
      if (r < 0 || r >= size || c < 0 || c >= size) return false;
      if (board[r][c] != -1) return false;
    }
    return true;
  }

  bool canShapeFitAnywhere(BlockShape shape) {
    for (int r = 0; r < size; r++) {
      for (int c = 0; c < size; c++) {
        if (canPlace(shape, r, c)) return true;
      }
    }
    return false;
  }

  bool hasAnyLegalMove() {
    for (final piece in tray) {
      if (piece != null && canShapeFitAnywhere(piece.shape)) {
        return true;
      }
    }
    return false;
  }

  ClearPreview previewClears(BlockShape shape, int anchorRow, int anchorCol) {
    if (!canPlace(shape, anchorRow, anchorCol)) {
      return const ClearPreview(rows: {}, cols: {});
    }

    final placedSet = <GridPos>{};
    for (final cell in shape.cells) {
      placedSet.add(GridPos(anchorRow + cell.row, anchorCol + cell.col));
    }

    final rows = <int>{};
    final cols = <int>{};

    for (int r = 0; r < size; r++) {
      bool full = true;
      for (int c = 0; c < size; c++) {
        if (board[r][c] == -1 && !placedSet.contains(GridPos(r, c))) {
          full = false;
          break;
        }
      }
      if (full) rows.add(r);
    }

    for (int c = 0; c < size; c++) {
      bool full = true;
      for (int r = 0; r < size; r++) {
        if (board[r][c] == -1 && !placedSet.contains(GridPos(r, c))) {
          full = false;
          break;
        }
      }
      if (full) cols.add(c);
    }

    return ClearPreview(rows: rows, cols: cols);
  }

  PlacementResult placePiece(int trayIndex, int anchorRow, int anchorCol) {
    final piece = tray[trayIndex];
    if (piece == null || !canPlace(piece.shape, anchorRow, anchorCol)) {
      throw StateError('Invalid placement');
    }

    // Place cells on board
    for (final cell in piece.shape.cells) {
      board[anchorRow + cell.row][anchorCol + cell.col] = piece.colorIndex;
    }
    tray[trayIndex] = null;
    blocksPlaced += 1;

    // Identify full rows and columns
    final clearedRows = <int>[];
    final clearedCols = <int>[];

    for (int r = 0; r < size; r++) {
      if (board[r].every((v) => v != -1)) {
        clearedRows.add(r);
      }
    }
    for (int c = 0; c < size; c++) {
      bool full = true;
      for (int r = 0; r < size; r++) {
        if (board[r][c] == -1) {
          full = false;
          break;
        }
      }
      if (full) clearedCols.add(c);
    }

    // Collect & clear cells
    final clearedSet = <GridPos>{};
    final clearedCells = <ClearedCellInfo>[];
    for (final r in clearedRows) {
      for (int c = 0; c < size; c++) {
        final pos = GridPos(r, c);
        if (clearedSet.add(pos)) {
          clearedCells.add(
            ClearedCellInfo(row: r, col: c, colorIndex: board[r][c]),
          );
        }
      }
    }
    for (final c in clearedCols) {
      for (int r = 0; r < size; r++) {
        final pos = GridPos(r, c);
        if (clearedSet.add(pos)) {
          clearedCells.add(
            ClearedCellInfo(row: r, col: c, colorIndex: board[r][c]),
          );
        }
      }
    }
    for (final cell in clearedCells) {
      board[cell.row][cell.col] = -1;
    }

    final totalLines = clearedRows.length + clearedCols.length;
    bool isPerfectBoard = false;

    int points = piece.shape.cells.length * 10;
    int coins = 0;

    if (totalLines > 0) {
      comboStreak += 1;
      _turnsSinceLastClear = 0;
      if (comboStreak > maxCombo) maxCombo = comboStreak;
      linesCleared += totalLines;

      final lineBonus = totalLines * 100 + (totalLines > 1 ? totalLines * totalLines * 45 : 0);
      final comboBonus = (comboStreak - 1) * 65;
      final feverMult = comboStreak >= 3 ? 2 : 1;
      points += (lineBonus + comboBonus) * feverMult;

      coins = totalLines * 3 + (comboStreak >= 2 ? comboStreak * 2 : 0);

      if (isBoardEmpty) {
        isPerfectBoard = true;
        points += 500;
        coins += 15;
      }
    } else {
      _turnsSinceLastClear += 1;
      // Forgiving grace: combo breaks only if 2 non-clear turns pass? No, classic Block Blast keeps it crisp on 3-piece feel or 2 turns!
      if (_turnsSinceLastClear >= 2) {
        comboStreak = 0;
      }
    }

    score += points;
    coinsEarnedThisRun += coins;

    bool newRecord = false;
    if (score > highScore) {
      if (!hasBrokenRecord && highScore > 0) {
        newRecord = true;
        hasBrokenRecord = true;
      }
      highScore = score;
    }

    // Refill tray when all 3 used
    if (tray.every((p) => p == null)) {
      dealNewTray();
    }

    isGameOver = !hasAnyLegalMove();

    return PlacementResult(
      pointsGained: points,
      coinsGained: coins,
      clearedRows: clearedRows,
      clearedCols: clearedCols,
      clearedCells: clearedCells,
      comboStreak: comboStreak,
      isFever: isFever,
      isPerfectBoard: isPerfectBoard,
      isNewRecord: newRecord,
      isGameOver: isGameOver,
    );
  }

  ClearedCellInfo? useHammer(int row, int col) {
    if (row < 0 || row >= size || col < 0 || col >= size) return null;
    final color = board[row][col];
    if (color == -1) return null;
    board[row][col] = -1;
    isGameOver = !hasAnyLegalMove();
    return ClearedCellInfo(row: row, col: col, colorIndex: color);
  }

  List<ClearedCellInfo> useRowBomb(int row) {
    if (row < 0 || row >= size) return const [];
    final cleared = <ClearedCellInfo>[];
    for (int c = 0; c < size; c++) {
      if (board[row][c] != -1) {
        cleared.add(ClearedCellInfo(row: row, col: c, colorIndex: board[row][c]));
        board[row][c] = -1;
      }
    }
    if (cleared.isNotEmpty) {
      score += 50 + cleared.length * 10;
      if (score > highScore) highScore = score;
    }
    isGameOver = !hasAnyLegalMove();
    return cleared;
  }

  void dealNewTray({bool guaranteePlayable = true}) {
    final fill = fillRatio;
    final candidates = BlockShapes.catalog;

    for (int i = 0; i < 3; i++) {
      tray[i] = _pickSmartPiece(candidates, fill);
    }

    // Smart fairness: ensure at least 1 piece in tray can fit right now
    if (guaranteePlayable && !hasAnyLegalMove()) {
      final fitting = candidates.where(canShapeFitAnywhere).toList();
      if (fitting.isNotEmpty) {
        // Pick a smaller fitting piece so the player gets a fair chance!
        fitting.sort((a, b) => a.cells.length.compareTo(b.cells.length));
        final pool = fitting.take(min(5, fitting.length)).toList();
        final chosen = pool[_rng.nextInt(pool.length)];
        tray[_rng.nextInt(3)] = _makePiece(chosen);
      }
    }
  }

  PieceInstance _pickSmartPiece(List<BlockShape> catalog, double fill) {
    int totalWeight = 0;
    final weights = <int>[];
    for (final s in catalog) {
      int w = s.weight;
      // When board is crowded, favor smaller & rescue shapes to stay fun & addictive
      if (fill > 0.60) {
        if (s.cells.length <= 3) w *= 3;
        if (s.cells.length >= 6) w = max(1, w ~/ 3);
      } else if (score < 350 && s.cells.length >= 7) {
        w = max(1, w ~/ 2);
      }
      weights.add(w);
      totalWeight += w;
    }

    int roll = _rng.nextInt(totalWeight);
    for (int i = 0; i < catalog.length; i++) {
      roll -= weights[i];
      if (roll < 0) {
        return _makePiece(catalog[i]);
      }
    }
    return _makePiece(catalog.first);
  }

  PieceInstance _makePiece(BlockShape shape) {
    final color = _rng.nextDouble() < 0.65
        ? shape.colorIndex
        : _rng.nextInt(7);
    return PieceInstance(
      uid: _nextUid++,
      shape: shape,
      colorIndex: color,
    );
  }
}
