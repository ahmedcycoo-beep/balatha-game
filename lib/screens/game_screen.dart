import 'dart:async';
import 'dart:math';

import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../game/game_engine.dart';
import '../game/models.dart';
import '../game/sound_service.dart';
import '../game/storage_service.dart';
import '../game/themes.dart';
import '../game/zaghloul_lines.dart';
import '../widgets/board_widget.dart';
import '../widgets/effects_layer.dart';
import '../widgets/mosaic_background.dart';
import '../widgets/piece_tray.dart';
import '../widgets/zaghloul_card.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({
    super.key,
    required this.storage,
    required this.sound,
  });

  final StorageService storage;
  final SoundService sound;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with TickerProviderStateMixin {
  static const double _dragLiftOffset = 82.0;

  late final GameEngine _engine;
  final GlobalKey _rootKey = GlobalKey();
  final GlobalKey _boardKey = GlobalKey();
  final EffectsController _effects = EffectsController();
  final Random _rng = Random();

  late final Ticker _ticker;
  Duration _lastElapsed = Duration.zero;
  late final AnimationController _pulseCtrl;

  // Screen shake
  double _shakeIntensity = 0.0;

  // Drag state
  int? _draggingTrayIdx;
  Offset? _dragGlobalPos;
  int? _ghostRow;
  int? _ghostCol;
  ClearPreview? _clearPreview;

  // Power-up targeting state
  PowerUpType? _activePowerUp;

  // Zaghloul mascot state
  ZaghloulMood _mood = ZaghloulMood.idle;
  String _message = ZaghloulLines.pick(ZaghloulLines.start);
  int _messageSeq = 0;
  Timer? _moodTimer;

  // Overlay state
  bool _isPaused = false;
  bool _showGameOver = false;
  bool _runRecorded = false;

  GameThemeData get _theme => GameThemes.byId(widget.storage.selectedThemeId);

  @override
  void initState() {
    super.initState();
    _engine = GameEngine(initialHighScore: widget.storage.highScore);
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    )..repeat(reverse: true);

    _ticker = createTicker((elapsed) {
      final dt = ((elapsed - _lastElapsed).inMicroseconds / 1e6).clamp(0.0, 0.05);
      _lastElapsed = elapsed;
      if (_effects.hasActiveEffects) {
        _effects.tick(dt);
      }
      if (_shakeIntensity > 0) {
        setState(() {
          _shakeIntensity = max(0.0, _shakeIntensity - dt * 36);
        });
      }
    });
    _ticker.start();
  }

  @override
  void dispose() {
    _moodTimer?.cancel();
    _ticker.dispose();
    _pulseCtrl.dispose();
    _effects.dispose();
    super.dispose();
  }

  void _say(String text, ZaghloulMood mood, {Duration? revertAfter}) {
    _moodTimer?.cancel();
    setState(() {
      _message = text;
      _mood = mood;
      _messageSeq += 1;
    });
    if (revertAfter != null) {
      _moodTimer = Timer(revertAfter, () {
        if (!mounted || _showGameOver) return;
        setState(() {
          _mood = _engine.fillRatio > 0.65 ? ZaghloulMood.worried : ZaghloulMood.idle;
        });
      });
    }
  }

  Rect _boardRectInRoot() {
    final rootBox = _rootKey.currentContext?.findRenderObject() as RenderBox?;
    final boardBox = _boardKey.currentContext?.findRenderObject() as RenderBox?;
    if (rootBox == null || boardBox == null) return Rect.zero;
    final topLeft = boardBox.localToGlobal(Offset.zero, ancestor: rootBox);
    return topLeft & boardBox.size;
  }

  Offset _cellCenterInRoot(int row, int col) {
    final rect = _boardRectInRoot();
    final cell = rect.width / GameEngine.size;
    return Offset(
      rect.left + (col + 0.5) * cell,
      rect.top + (row + 0.5) * cell,
    );
  }

  void _updateDrag(int trayIdx, Offset globalPos) {
    final piece = _engine.tray[trayIdx];
    if (piece == null) return;

    final boardBox = _boardKey.currentContext?.findRenderObject() as RenderBox?;
    int? r;
    int? c;
    ClearPreview? preview;

    if (boardBox != null) {
      final cellSize = boardBox.size.width / GameEngine.size;
      final pieceW = piece.shape.cols * cellSize;
      final pieceH = piece.shape.rows * cellSize;
      final topLeftGlobal = Offset(
        globalPos.dx - pieceW / 2,
        globalPos.dy - _dragLiftOffset - pieceH / 2,
      );
      final localTopLeft = boardBox.globalToLocal(topLeftGlobal);
      final candRow = (localTopLeft.dy / cellSize).round();
      final candCol = (localTopLeft.dx / cellSize).round();

      if (_engine.canPlace(piece.shape, candRow, candCol)) {
        r = candRow;
        c = candCol;
        preview = _engine.previewClears(piece.shape, r, c);
      }
    }

    setState(() {
      _draggingTrayIdx = trayIdx;
      _dragGlobalPos = globalPos;
      _ghostRow = r;
      _ghostCol = c;
      _clearPreview = preview;
    });
  }

  Future<void> _finishDrag() async {
    final idx = _draggingTrayIdx;
    final r = _ghostRow;
    final c = _ghostCol;

    setState(() {
      _draggingTrayIdx = null;
      _dragGlobalPos = null;
      _ghostRow = null;
      _ghostCol = null;
      _clearPreview = null;
    });

    if (idx == null || r == null || c == null) return;

    final result = _engine.placePiece(idx, r, c);
    await _handlePlacementResult(result, r, c);
  }

  Future<void> _handlePlacementResult(PlacementResult res, int anchorR, int anchorC) async {
    final rect = _boardRectInRoot();
    final cellSize = rect.width / GameEngine.size;
    final anchorCenter = _cellCenterInRoot(anchorR, anchorC);

    if (res.coinsGained > 0) {
      await widget.storage.addCoins(res.coinsGained);
    }
    if (res.totalLinesCleared > 0 || res.comboStreak > 0) {
      await widget.storage.updateMissionProgress(
        linesAdded: res.totalLinesCleared,
        bestCombo: res.comboStreak,
        runScore: _engine.score,
      );
    }
    await widget.storage.setHighScore(_engine.highScore);

    if (res.totalLinesCleared > 0) {
      widget.sound.clear(res.totalLinesCleared, res.comboStreak);

      // Golden sweep beams
      for (final row in res.clearedRows) {
        _effects.addBeam(isRow: true, index: row, color: _theme.accent);
      }
      for (final col in res.clearedCols) {
        _effects.addBeam(isRow: false, index: col, color: _theme.accent);
      }

      // Shatter every cleared tile
      for (final cell in res.clearedCells) {
        final palette = _theme.tileAt(cell.colorIndex);
        _effects.burstCell(
          center: _cellCenterInRoot(cell.row, cell.col),
          cellSize: cellSize,
          color: palette.base,
          glowColor: palette.light,
          count: res.totalLinesCleared >= 2 ? 10 : 7,
        );
      }

      // Center shockwave & shake
      final midCenter = rect.center;
      _effects.addShockwave(
        midCenter,
        res.isFever ? const Color(0xFFFFD54F) : _theme.accent,
        maxRadius: rect.width * (res.totalLinesCleared >= 2 ? 0.68 : 0.45),
      );
      _shakeIntensity = min(14.0, 4.5 + res.totalLinesCleared * 2.5 + res.comboStreak * 1.2);

      // Confetti for big plays!
      if (res.totalLinesCleared >= 2 || res.comboStreak >= 3 || res.isPerfectBoard) {
        _effects.confettiBurst(
          midCenter,
          _theme.tiles.map((p) => p.light).toList() + [_theme.accent],
          count: res.isPerfectBoard ? 55 : 32,
        );
      }

      // Floating score label
      _effects.addFloatingLabel(
        text: '+${res.pointsGained}',
        position: Offset(midCenter.dx, midCenter.dy - 24),
        color: res.isFever ? const Color(0xFFFFD54F) : Colors.white,
        fontSize: res.totalLinesCleared >= 2 ? 34 : 28,
      );

      if (res.isPerfectBoard) {
        _effects.addFloatingLabel(
          text: 'اللوحة لمعت! +500',
          position: Offset(midCenter.dx, midCenter.dy + 22),
          color: const Color(0xFF4ADE80),
          fontSize: 22,
        );
        _say(ZaghloulLines.pick(ZaghloulLines.perfectBoard), ZaghloulMood.hype,
            revertAfter: const Duration(milliseconds: 2800));
      } else if (res.isNewRecord) {
        _say(ZaghloulLines.pick(ZaghloulLines.newRecord), ZaghloulMood.hype,
            revertAfter: const Duration(milliseconds: 2600));
      } else if (res.isFever) {
        _effects.addFloatingLabel(
          text: '🔥 شعللها ×${res.comboStreak}!',
          position: Offset(midCenter.dx, midCenter.dy + 18),
          color: const Color(0xFFFF9100),
          fontSize: 24,
        );
        _say(ZaghloulLines.pick(ZaghloulLines.fever), ZaghloulMood.hype,
            revertAfter: const Duration(milliseconds: 2200));
      } else if (res.comboStreak >= 2) {
        _effects.addFloatingLabel(
          text: 'كومبو ×${res.comboStreak}!',
          position: Offset(midCenter.dx, midCenter.dy + 18),
          color: _theme.accentSoft,
          fontSize: 23,
        );
        _say(ZaghloulLines.pick(ZaghloulLines.combo), ZaghloulMood.hype,
            revertAfter: const Duration(milliseconds: 2000));
      } else if (res.totalLinesCleared >= 2) {
        _say(ZaghloulLines.pick(ZaghloulLines.clearMulti), ZaghloulMood.hype,
            revertAfter: const Duration(milliseconds: 2000));
      } else {
        _say(ZaghloulLines.pick(ZaghloulLines.clear1), ZaghloulMood.hype,
            revertAfter: const Duration(milliseconds: 1600));
      }
    } else {
      widget.sound.place();
      _effects.addFloatingLabel(
        text: '+${res.pointsGained}',
        position: anchorCenter,
        color: _theme.accentSoft,
        fontSize: 18,
      );
      if (_engine.fillRatio > 0.65) {
        _say(ZaghloulLines.pick(ZaghloulLines.worried), ZaghloulMood.worried);
      } else if (_rng.nextDouble() < 0.45) {
        _say(ZaghloulLines.pick(ZaghloulLines.place), ZaghloulMood.idle);
      }
    }

    if (res.isGameOver) {
      await _triggerGameOver();
    }

    if (mounted) setState(() {});
  }

  Future<void> _triggerGameOver() async {
    if (!_runRecorded) {
      _runRecorded = true;
      await widget.storage.recordRunStats(
        score: _engine.score,
        lines: _engine.linesCleared,
        runMaxCombo: _engine.maxCombo,
        blocks: _engine.blocksPlaced,
      );
    }
    widget.sound.gameOver();
    _say(
      _engine.hasBrokenRecord
          ? ZaghloulLines.pick(ZaghloulLines.newRecord)
          : ZaghloulLines.pick(ZaghloulLines.gameOver),
      _engine.hasBrokenRecord ? ZaghloulMood.hype : ZaghloulMood.worried,
    );
    await Future<void>.delayed(const Duration(milliseconds: 450));
    if (!mounted) return;
    setState(() => _showGameOver = true);
    if (_engine.hasBrokenRecord) {
      final rect = _boardRectInRoot();
      _effects.confettiBurst(
        rect.center,
        _theme.tiles.map((p) => p.light).toList() + [_theme.accent],
        count: 60,
      );
    }
  }

  Future<void> _onPowerUpTap(PowerUpType type) async {
    if (_showGameOver || _isPaused) return;
    if (_activePowerUp == type) {
      setState(() => _activePowerUp = null);
      return;
    }

    if (widget.storage.coins < type.cost) {
      widget.sound.button();
      _say('محتاج ${type.cost} جنيه يا معلم!', ZaghloulMood.worried,
          revertAfter: const Duration(milliseconds: 1800));
      return;
    }

    if (type == PowerUpType.shuffle) {
      final ok = await widget.storage.spendCoins(type.cost);
      if (!ok) return;
      _engine.dealNewTray(guaranteePlayable: true);
      _engine.isGameOver = !_engine.hasAnyLegalMove();
      widget.sound.powerUp();
      _say(ZaghloulLines.pick(ZaghloulLines.shuffle), ZaghloulMood.hype,
          revertAfter: const Duration(milliseconds: 1800));
      setState(() => _activePowerUp = null);
      return;
    }

    widget.sound.button();
    setState(() => _activePowerUp = type);
    _say(type.hint, ZaghloulMood.idle);
  }

  Future<void> _onBoardCellTap(int row, int col) async {
    final p = _activePowerUp;
    if (p == null) return;

    if (p == PowerUpType.hammer) {
      final cell = _engine.useHammer(row, col);
      if (cell == null) return;
      await widget.storage.spendCoins(p.cost);
      widget.sound.hammer();
      final rect = _boardRectInRoot();
      final palette = _theme.tileAt(cell.colorIndex);
      _effects.burstCell(
        center: _cellCenterInRoot(row, col),
        cellSize: rect.width / GameEngine.size,
        color: palette.base,
        glowColor: palette.light,
        count: 18,
      );
      _shakeIntensity = 7.0;
      _say(ZaghloulLines.pick(ZaghloulLines.hammer), ZaghloulMood.hype,
          revertAfter: const Duration(milliseconds: 1800));
      setState(() => _activePowerUp = null);
      return;
    }

    if (p == PowerUpType.rowBomb) {
      final cleared = _engine.useRowBomb(row);
      if (cleared.isEmpty) return;
      await widget.storage.spendCoins(p.cost);
      widget.sound.powerUp();
      final rect = _boardRectInRoot();
      _effects.addBeam(isRow: true, index: row, color: const Color(0xFFFF6E40));
      for (final c in cleared) {
        final palette = _theme.tileAt(c.colorIndex);
        _effects.burstCell(
          center: _cellCenterInRoot(c.row, c.col),
          cellSize: rect.width / GameEngine.size,
          color: palette.base,
          glowColor: const Color(0xFFFFD54F),
          count: 10,
        );
      }
      _shakeIntensity = 12.0;
      _say(ZaghloulLines.pick(ZaghloulLines.bomb), ZaghloulMood.hype,
          revertAfter: const Duration(milliseconds: 2000));
      setState(() => _activePowerUp = null);
    }
  }

  void _restartGame() {
    widget.sound.button();
    _moodTimer?.cancel();
    _effects.clear();
    _engine.reset(highScore: widget.storage.highScore);
    setState(() {
      _activePowerUp = null;
      _draggingTrayIdx = null;
      _dragGlobalPos = null;
      _ghostRow = null;
      _ghostCol = null;
      _clearPreview = null;
      _isPaused = false;
      _showGameOver = false;
      _runRecorded = false;
      _shakeIntensity = 0;
      _mood = ZaghloulMood.idle;
      _message = ZaghloulLines.pick(ZaghloulLines.start);
      _messageSeq += 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = _theme;
    final boardRect = _boardRectInRoot();
    final cellSize = boardRect.width > 0 ? boardRect.width / GameEngine.size : 40.0;

    final shakeDx = _shakeIntensity > 0 ? (_rng.nextDouble() - 0.5) * _shakeIntensity * 1.4 : 0.0;
    final shakeDy = _shakeIntensity > 0 ? (_rng.nextDouble() - 0.5) * _shakeIntensity * 1.4 : 0.0;

    final rootBox = _rootKey.currentContext?.findRenderObject() as RenderBox?;
    Offset? dragLocal;
    if (_dragGlobalPos != null && rootBox != null) {
      dragLocal = rootBox.globalToLocal(_dragGlobalPos!);
    }

    return Scaffold(
      body: MosaicBackground(
        theme: t,
        isFever: _engine.isFever,
        child: SafeArea(
          child: Stack(
            key: _rootKey,
            children: [
              // Main vertical game layout
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
                child: Column(
                  children: [
                    // HUD Top bar
                    _buildHud(t),
                    const SizedBox(height: 8),

                    // Animated Uncle Zaghloul mascot card
                    ZaghloulCard(
                      mood: _mood,
                      message: _message,
                      theme: t,
                      comboStreak: _engine.comboStreak,
                      isFever: _engine.isFever,
                      messageSeq: _messageSeq,
                    ),
                    const SizedBox(height: 10),

                    // Board centered with shake transform
                    Expanded(
                      child: Center(
                        child: Transform.translate(
                          offset: Offset(shakeDx, shakeDy),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 420),
                            child: AnimatedBuilder(
                              animation: _pulseCtrl,
                              builder: (context, _) {
                                return BoardWidget(
                                  board: _engine.board,
                                  theme: t,
                                  boardKey: _boardKey,
                                  ghostPiece: _draggingTrayIdx != null
                                      ? _engine.tray[_draggingTrayIdx!]
                                      : null,
                                  ghostRow: _ghostRow,
                                  ghostCol: _ghostCol,
                                  clearPreview: _clearPreview,
                                  activePowerUp: _activePowerUp,
                                  isFever: _engine.isFever,
                                  pulseValue: _pulseCtrl.value,
                                  onCellTap: _onBoardCellTap,
                                );
                              },
                            ),
                          ),
                        ),
                      ),
                    ),

                    // Active power-up cancel hint bar
                    if (_activePowerUp != null)
                      Container(
                        margin: const EdgeInsets.only(bottom: 6),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFF5722).withValues(alpha: 0.92),
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _activePowerUp!.hint,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(width: 8),
                            InkWell(
                              onTap: () => setState(() => _activePowerUp = null),
                              child: const Icon(Icons.close_rounded, color: Colors.white, size: 18),
                            ),
                          ],
                        ),
                      ),

                    // 3-Piece draggable tray
                    Container(
                      height: 112,
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                      decoration: BoxDecoration(
                        color: t.surface.withValues(alpha: 0.65),
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                          color: t.surfaceBorder.withValues(alpha: 0.8),
                          width: 1.3,
                        ),
                      ),
                      child: Row(
                        children: List.generate(3, (i) {
                          final piece = _engine.tray[i];
                          final fits = piece != null && _engine.canShapeFitAnywhere(piece.shape);
                          return PieceTraySlot(
                            piece: piece,
                            theme: t,
                            canFit: fits,
                            isDraggingThis: _draggingTrayIdx == i,
                            onPanStart: (details) {
                              if (piece == null || _activePowerUp != null || _showGameOver || _isPaused) {
                                return;
                              }
                              widget.sound.pick();
                              _updateDrag(i, details.globalPosition);
                            },
                            onPanUpdate: (details) {
                              if (_draggingTrayIdx != i) return;
                              _updateDrag(i, details.globalPosition);
                            },
                            onPanEnd: (_) {
                              if (_draggingTrayIdx != i) return;
                              _finishDrag();
                            },
                            onPanCancel: () {
                              if (_draggingTrayIdx != i) return;
                              setState(() {
                                _draggingTrayIdx = null;
                                _dragGlobalPos = null;
                                _ghostRow = null;
                                _ghostCol = null;
                                _clearPreview = null;
                              });
                            },
                          );
                        }),
                      ),
                    ),

                    const SizedBox(height: 8),

                    // Power-Ups bar
                    _buildPowerUpsBar(t),
                  ],
                ),
              ),

              // Floating VFX particle/beam/label overlay
              if (boardRect.width > 0)
                IgnorePointer(
                  child: CustomPaint(
                    size: Size.infinite,
                    painter: EffectsPainter(
                      controller: _effects,
                      boardRect: boardRect,
                      gridSize: GameEngine.size,
                    ),
                  ),
                ),

              // Floating dragged piece lifted above the finger
              if (_draggingTrayIdx != null &&
                  dragLocal != null &&
                  _engine.tray[_draggingTrayIdx!] != null)
                Builder(
                  builder: (_) {
                    final piece = _engine.tray[_draggingTrayIdx!]!;
                    final w = piece.shape.cols * cellSize;
                    final h = piece.shape.rows * cellSize;
                    return Positioned(
                      left: dragLocal!.dx - w / 2,
                      top: dragLocal.dy - _dragLiftOffset - h / 2,
                      child: IgnorePointer(
                        child: CustomPaint(
                          size: Size(w, h),
                          painter: PiecePreviewPainter(
                            piece: piece,
                            theme: t,
                            cellSize: cellSize,
                            opacity: 0.96,
                            drawShadow: true,
                          ),
                        ),
                      ),
                    );
                  },
                ),

              // Pause overlay
              if (_isPaused) _buildPauseOverlay(t),

              // Game Over overlay
              if (_showGameOver) _buildGameOverOverlay(t),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHud(GameThemeData t) {
    return Row(
      children: [
        _iconBtn(
          t,
          icon: Icons.pause_rounded,
          onTap: () {
            widget.sound.button();
            setState(() => _isPaused = true);
          },
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: t.surface.withValues(alpha: 0.88),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: t.surfaceBorder),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'النقاط',
                      style: TextStyle(
                        color: t.textMuted,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      '${_engine.score}',
                      style: TextStyle(
                        color: t.textPrimary,
                        fontSize: 19,
                        fontWeight: FontWeight.w900,
                        height: 1.05,
                      ),
                    ),
                  ],
                ),
                Container(width: 1, height: 26, color: t.surfaceBorder),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.emoji_events_rounded, color: t.accent, size: 12),
                        const SizedBox(width: 2),
                        Text(
                          'الأعلى',
                          style: TextStyle(
                            color: t.textMuted,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      '${_engine.highScore}',
                      style: TextStyle(
                        color: t.accent,
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                        height: 1.05,
                      ),
                    ),
                  ],
                ),
                Container(width: 1, height: 26, color: t.surfaceBorder),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.monetization_on_rounded, color: Color(0xFFFFD54F), size: 18),
                    const SizedBox(width: 4),
                    Text(
                      '${widget.storage.coins}',
                      style: TextStyle(
                        color: t.accentSoft,
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        _iconBtn(
          t,
          icon: widget.storage.soundEnabled ? Icons.volume_up_rounded : Icons.volume_off_rounded,
          onTap: () async {
            final next = !widget.storage.soundEnabled;
            await widget.storage.setSound(next);
            widget.sound.soundEnabled = next;
            if (next) widget.sound.button();
            setState(() {});
          },
        ),
      ],
    );
  }

  Widget _iconBtn(GameThemeData t, {required IconData icon, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: t.surface.withValues(alpha: 0.90),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: t.surfaceBorder),
        ),
        child: Icon(icon, color: t.accent, size: 22),
      ),
    );
  }

  Widget _buildPowerUpsBar(GameThemeData t) {
    return Row(
      children: PowerUpType.values.map((type) {
        final active = _activePowerUp == type;
        final canAfford = widget.storage.coins >= type.cost;
        final icon = type == PowerUpType.hammer
            ? Icons.gavel_rounded
            : type == PowerUpType.shuffle
                ? Icons.shuffle_rounded
                : Icons.rocket_launch_rounded;
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => _onPowerUpTap(type),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 6),
                decoration: BoxDecoration(
                  color: active
                      ? const Color(0xFFFF5722)
                      : t.surface.withValues(alpha: canAfford ? 0.92 : 0.55),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: active
                        ? Colors.white
                        : canAfford
                            ? t.accent.withValues(alpha: 0.65)
                            : t.surfaceBorder,
                    width: active ? 2 : 1.2,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      icon,
                      color: active ? Colors.white : (canAfford ? t.accent : t.textMuted),
                      size: 19,
                    ),
                    const SizedBox(width: 5),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          type.label,
                          style: TextStyle(
                            color: active ? Colors.white : t.textPrimary,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                            height: 1.05,
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.monetization_on_rounded,
                              color: active ? Colors.white70 : const Color(0xFFFFD54F),
                              size: 11,
                            ),
                            const SizedBox(width: 2),
                            Text(
                              '${type.cost}',
                              style: TextStyle(
                                color: active ? Colors.white : t.accentSoft,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w900,
                                height: 1.0,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildPauseOverlay(GameThemeData t) {
    return Container(
      color: Colors.black.withValues(alpha: 0.68),
      alignment: Alignment.center,
      padding: const EdgeInsets.all(24),
      child: Container(
        width: double.infinity,
        constraints: const BoxConstraints(maxWidth: 330),
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: t.bgTop,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: t.accent, width: 2.2),
          boxShadow: const [BoxShadow(color: Colors.black54, blurRadius: 24)],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'استراحة كوباية شاي',
              style: TextStyle(
                color: t.accent,
                fontSize: 22,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: () {
                  widget.sound.button();
                  setState(() => _isPaused = false);
                },
                icon: const Icon(Icons.play_arrow_rounded),
                label: const Text('كمّل اللعب', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: t.accent,
                  foregroundColor: const Color(0xFF231200),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton.icon(
                onPressed: _restartGame,
                icon: Icon(Icons.replay_rounded, color: t.textPrimary),
                label: Text('جولة جديدة', style: TextStyle(color: t.textPrimary, fontSize: 15, fontWeight: FontWeight.w800)),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: t.surfaceBorder, width: 1.5),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              height: 46,
              child: TextButton.icon(
                onPressed: () {
                  widget.sound.button();
                  Navigator.pop(context);
                },
                icon: Icon(Icons.home_rounded, color: t.textMuted),
                label: Text('الرئيسية', style: TextStyle(color: t.textMuted, fontSize: 15, fontWeight: FontWeight.w700)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGameOverOverlay(GameThemeData t) {
    final isRecord = _engine.hasBrokenRecord;
    return Container(
      color: Colors.black.withValues(alpha: 0.72),
      alignment: Alignment.center,
      padding: const EdgeInsets.all(22),
      child: Container(
        width: double.infinity,
        constraints: const BoxConstraints(maxWidth: 350),
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [t.bgTop, t.bgBottom],
          ),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: isRecord ? const Color(0xFFFFD54F) : t.accent,
            width: 2.6,
          ),
          boxShadow: [
            BoxShadow(
              color: t.accent.withValues(alpha: 0.30),
              blurRadius: 28,
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isRecord)
              Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [Color(0xFFFF9100), Color(0xFFFFD54F)]),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: const Text(
                  '🏆 رقم قياسي جديد!',
                  style: TextStyle(
                    color: Color(0xFF231200),
                    fontWeight: FontWeight.w900,
                    fontSize: 13,
                  ),
                ),
              ),
            Container(
              width: 104,
              height: 104,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: t.accent, width: 3.5),
                boxShadow: [BoxShadow(color: t.accent.withValues(alpha: 0.4), blurRadius: 18)],
              ),
              child: ClipOval(
                child: Image.asset(
                  isRecord ? 'assets/images/zaghloul_hype.jpg' : 'assets/images/zaghloul_worried.jpg',
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              isRecord ? 'يا بطل الأبطال!' : 'انتهت الجولة!',
              style: TextStyle(
                color: t.textPrimary,
                fontSize: 25,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${_engine.score}',
              style: TextStyle(
                color: t.accent,
                fontSize: 44,
                fontWeight: FontWeight.w900,
                height: 1.0,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _endStat(t, 'الأعلى', '${_engine.highScore}'),
                const SizedBox(width: 8),
                _endStat(t, 'صفوف', '${_engine.linesCleared}'),
                const SizedBox(width: 8),
                _endStat(t, 'كومبو', '×${_engine.maxCombo}'),
                const SizedBox(width: 8),
                _endStat(t, 'جنيهات', '+${_engine.coinsEarnedThisRun}'),
              ],
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton.icon(
                onPressed: _restartGame,
                icon: const Icon(Icons.replay_rounded, size: 24),
                label: const Text(
                  'العب تاني',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: t.accent,
                  foregroundColor: const Color(0xFF231200),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                ),
              ),
            ),
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: () {
                widget.sound.button();
                Navigator.pop(context);
              },
              icon: Icon(Icons.home_rounded, color: t.textMuted),
              label: Text(
                'العودة للرئيسية',
                style: TextStyle(color: t.textMuted, fontSize: 15, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _endStat(GameThemeData t, String label, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        decoration: BoxDecoration(
          color: t.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: t.surfaceBorder),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                color: t.textPrimary,
                fontSize: 15,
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
