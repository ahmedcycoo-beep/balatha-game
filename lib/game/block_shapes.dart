class GridPos {
  const GridPos(this.row, this.col);

  final int row;
  final int col;

  @override
  bool operator ==(Object other) =>
      other is GridPos && other.row == row && other.col == col;

  @override
  int get hashCode => Object.hash(row, col);
}

class BlockShape {
  const BlockShape({
    required this.id,
    required this.cells,
    required this.colorIndex,
    this.weight = 10,
  });

  final String id;
  final List<GridPos> cells;
  final int colorIndex;
  final int weight;

  int get rows {
    int maxR = 0;
    for (final c in cells) {
      if (c.row > maxR) maxR = c.row;
    }
    return maxR + 1;
  }

  int get cols {
    int maxC = 0;
    for (final c in cells) {
      if (c.col > maxC) maxC = c.col;
    }
    return maxC + 1;
  }
}

class BlockShapes {
  static const List<BlockShape> catalog = [
    // Small singles & pairs (great rescue pieces)
    BlockShape(id: 'dot', cells: [GridPos(0, 0)], colorIndex: 1, weight: 8),
    BlockShape(
      id: 'h2',
      cells: [GridPos(0, 0), GridPos(0, 1)],
      colorIndex: 0,
      weight: 12,
    ),
    BlockShape(
      id: 'v2',
      cells: [GridPos(0, 0), GridPos(1, 0)],
      colorIndex: 0,
      weight: 12,
    ),

    // Lines of 3
    BlockShape(
      id: 'h3',
      cells: [GridPos(0, 0), GridPos(0, 1), GridPos(0, 2)],
      colorIndex: 3,
      weight: 12,
    ),
    BlockShape(
      id: 'v3',
      cells: [GridPos(0, 0), GridPos(1, 0), GridPos(2, 0)],
      colorIndex: 3,
      weight: 12,
    ),

    // Lines of 4
    BlockShape(
      id: 'h4',
      cells: [GridPos(0, 0), GridPos(0, 1), GridPos(0, 2), GridPos(0, 3)],
      colorIndex: 4,
      weight: 8,
    ),
    BlockShape(
      id: 'v4',
      cells: [GridPos(0, 0), GridPos(1, 0), GridPos(2, 0), GridPos(3, 0)],
      colorIndex: 4,
      weight: 8,
    ),

    // Lines of 5
    BlockShape(
      id: 'h5',
      cells: [
        GridPos(0, 0),
        GridPos(0, 1),
        GridPos(0, 2),
        GridPos(0, 3),
        GridPos(0, 4),
      ],
      colorIndex: 2,
      weight: 5,
    ),
    BlockShape(
      id: 'v5',
      cells: [
        GridPos(0, 0),
        GridPos(1, 0),
        GridPos(2, 0),
        GridPos(3, 0),
        GridPos(4, 0),
      ],
      colorIndex: 2,
      weight: 5,
    ),

    // Squares & rectangles
    BlockShape(
      id: 'sq2',
      cells: [
        GridPos(0, 0),
        GridPos(0, 1),
        GridPos(1, 0),
        GridPos(1, 1),
      ],
      colorIndex: 1,
      weight: 14,
    ),
    BlockShape(
      id: 'sq3',
      cells: [
        GridPos(0, 0),
        GridPos(0, 1),
        GridPos(0, 2),
        GridPos(1, 0),
        GridPos(1, 1),
        GridPos(1, 2),
        GridPos(2, 0),
        GridPos(2, 1),
        GridPos(2, 2),
      ],
      colorIndex: 2,
      weight: 5,
    ),
    BlockShape(
      id: 'r23',
      cells: [
        GridPos(0, 0),
        GridPos(0, 1),
        GridPos(0, 2),
        GridPos(1, 0),
        GridPos(1, 1),
        GridPos(1, 2),
      ],
      colorIndex: 5,
      weight: 6,
    ),
    BlockShape(
      id: 'r32',
      cells: [
        GridPos(0, 0),
        GridPos(0, 1),
        GridPos(1, 0),
        GridPos(1, 1),
        GridPos(2, 0),
        GridPos(2, 1),
      ],
      colorIndex: 5,
      weight: 6,
    ),

    // Small corners (3 cells)
    BlockShape(
      id: 'c_tl',
      cells: [GridPos(0, 0), GridPos(0, 1), GridPos(1, 0)],
      colorIndex: 6,
      weight: 9,
    ),
    BlockShape(
      id: 'c_tr',
      cells: [GridPos(0, 0), GridPos(0, 1), GridPos(1, 1)],
      colorIndex: 6,
      weight: 9,
    ),
    BlockShape(
      id: 'c_bl',
      cells: [GridPos(0, 0), GridPos(1, 0), GridPos(1, 1)],
      colorIndex: 6,
      weight: 9,
    ),
    BlockShape(
      id: 'c_br',
      cells: [GridPos(0, 1), GridPos(1, 0), GridPos(1, 1)],
      colorIndex: 6,
      weight: 9,
    ),

    // L & J shapes (4 cells)
    BlockShape(
      id: 'l_down',
      cells: [GridPos(0, 0), GridPos(1, 0), GridPos(2, 0), GridPos(2, 1)],
      colorIndex: 0,
      weight: 8,
    ),
    BlockShape(
      id: 'j_down',
      cells: [GridPos(0, 1), GridPos(1, 1), GridPos(2, 0), GridPos(2, 1)],
      colorIndex: 3,
      weight: 8,
    ),
    BlockShape(
      id: 'l_right',
      cells: [GridPos(0, 0), GridPos(0, 1), GridPos(0, 2), GridPos(1, 0)],
      colorIndex: 0,
      weight: 7,
    ),
    BlockShape(
      id: 'j_right',
      cells: [GridPos(0, 0), GridPos(0, 1), GridPos(0, 2), GridPos(1, 2)],
      colorIndex: 3,
      weight: 7,
    ),

    // Big corners (5 cells)
    BlockShape(
      id: 'bl_tl',
      cells: [
        GridPos(0, 0),
        GridPos(0, 1),
        GridPos(0, 2),
        GridPos(1, 0),
        GridPos(2, 0),
      ],
      colorIndex: 5,
      weight: 4,
    ),
    BlockShape(
      id: 'bl_br',
      cells: [
        GridPos(0, 2),
        GridPos(1, 2),
        GridPos(2, 0),
        GridPos(2, 1),
        GridPos(2, 2),
      ],
      colorIndex: 5,
      weight: 4,
    ),

    // T-shapes
    BlockShape(
      id: 't_up',
      cells: [GridPos(0, 1), GridPos(1, 0), GridPos(1, 1), GridPos(1, 2)],
      colorIndex: 4,
      weight: 7,
    ),
    BlockShape(
      id: 't_down',
      cells: [GridPos(0, 0), GridPos(0, 1), GridPos(0, 2), GridPos(1, 1)],
      colorIndex: 4,
      weight: 7,
    ),

    // S & Z shapes
    BlockShape(
      id: 's_h',
      cells: [GridPos(0, 1), GridPos(0, 2), GridPos(1, 0), GridPos(1, 1)],
      colorIndex: 2,
      weight: 6,
    ),
    BlockShape(
      id: 'z_h',
      cells: [GridPos(0, 0), GridPos(0, 1), GridPos(1, 1), GridPos(1, 2)],
      colorIndex: 1,
      weight: 6,
    ),
  ];
}
