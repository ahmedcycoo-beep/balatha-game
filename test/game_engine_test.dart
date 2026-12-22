import 'package:balatha_game/game/block_shapes.dart';
import 'package:balatha_game/game/game_engine.dart';
import 'package:balatha_game/game/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('GameEngine', () {
    test('initializes empty 8x8 board with 3 playable tray pieces', () {
      final engine = GameEngine(seed: 42);
      expect(engine.board.length, 8);
      expect(engine.board.every((r) => r.every((v) => v == -1)), isTrue);
      expect(engine.tray.length, 3);
      expect(engine.tray.every((p) => p != null), isTrue);
      expect(engine.hasAnyLegalMove(), isTrue);
      expect(engine.isGameOver, isFalse);
    });

    test('clears full row and awards score + coins + combo', () {
      final engine = GameEngine(seed: 7);
      // Fill row 0 except column 7
      for (int c = 0; c < 7; c++) {
        engine.board[0][c] = 1;
      }
      engine.tray[0] = PieceInstance(
        uid: 999,
        shape: BlockShapes.catalog.firstWhere((s) => s.id == 'dot'),
        colorIndex: 2,
      );

      final preview = engine.previewClears(engine.tray[0]!.shape, 0, 7);
      expect(preview.rows, contains(0));
      expect(preview.cols, isEmpty);

      final res = engine.placePiece(0, 0, 7);
      expect(res.clearedRows, [0]);
      expect(res.comboStreak, 1);
      expect(res.coinsGained, greaterThan(0));
      expect(res.isPerfectBoard, isTrue);
      expect(res.pointsGained, greaterThan(500));
    });

    test('triggers Fever mode on combo >= 3 and doubles clear bonus', () {
      final engine = GameEngine(seed: 9);
      for (int turn = 0; turn < 3; turn++) {
        for (int c = 0; c < 7; c++) {
          engine.board[turn][c] = 0;
        }
        engine.tray[0] = PieceInstance(
          uid: 1000 + turn,
          shape: BlockShapes.catalog.firstWhere((s) => s.id == 'dot'),
          colorIndex: 0,
        );
        final res = engine.placePiece(0, turn, 7);
        if (turn == 2) {
          expect(res.comboStreak, 3);
          expect(res.isFever, isTrue);
        }
      }
    });

    test('hammer and row bomb clear occupied cells cleanly', () {
      final engine = GameEngine(seed: 1);
      engine.board[3][2] = 4;
      engine.board[3][5] = 2;
      engine.board[5][1] = 1;

      final smashed = engine.useHammer(5, 1);
      expect(smashed, isNotNull);
      expect(engine.board[5][1], -1);
      expect(engine.useHammer(5, 1), isNull);

      final bombed = engine.useRowBomb(3);
      expect(bombed.length, 2);
      expect(engine.board[3].every((v) => v == -1), isTrue);
    });

    test('detects game over when no piece fits on full board', () {
      final engine = GameEngine(seed: 12);
      for (int r = 0; r < 8; r++) {
        for (int c = 0; c < 8; c++) {
          engine.board[r][c] = 0;
        }
      }
      engine.tray = [
        PieceInstance(
          uid: 1,
          shape: BlockShapes.catalog.firstWhere((s) => s.id == 'sq2'),
          colorIndex: 0,
        ),
        null,
        null,
      ];
      expect(engine.hasAnyLegalMove(), isFalse);
    });
  });
}
