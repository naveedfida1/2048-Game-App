import 'dart:math';

/// Direction enum for swipe gestures
enum Direction { up, down, left, right }

/// GameLogic class handles all game mechanics:
/// - Moving tiles in different directions
/// - Merging tiles with same values
/// - Score calculation
/// - Game over detection
/// - Adding random tiles
class GameLogic {
  int lastScore = 0;
  final Random _random = Random();

  /// Moves tiles in the specified direction and merges matching tiles
  /// Returns true if any tile moved, false otherwise
  bool moveTiles(List<List<int>> grid, Direction direction) {
    lastScore = 0;
    bool moved = false;
    // Store previous grid state for undo functionality if needed
    // final previousGrid = grid.map((row) => row.toList()).toList();

    switch (direction) {
      case Direction.left:
        moved = _moveLeft(grid);
        break;
      case Direction.right:
        moved = _moveRight(grid);
        break;
      case Direction.up:
        moved = _moveUp(grid);
        break;
      case Direction.down:
        moved = _moveDown(grid);
        break;
    }

    return moved;
  }

  /// Moves tiles to the left and merges matching tiles
  bool _moveLeft(List<List<int>> grid) {
    bool moved = false;
    for (int i = 0; i < 4; i++) {
      List<int> row = grid[i].where((tile) => tile != 0).toList();
      List<int> newRow = [];

      // Merge adjacent tiles with same value
      for (int j = 0; j < row.length; j++) {
        if (j < row.length - 1 && row[j] == row[j + 1]) {
          int mergedValue = row[j] * 2;
          newRow.add(mergedValue);
          lastScore += mergedValue;
          j++; // Skip next tile as it's merged
        } else {
          newRow.add(row[j]);
        }
      }

      // Fill remaining spaces with zeros
      while (newRow.length < 4) {
        newRow.add(0);
      }

      // Check if row changed
      if (!_listsEqual(grid[i], newRow)) {
        moved = true;
      }

      grid[i] = newRow;
    }
    return moved;
  }

  /// Moves tiles to the right and merges matching tiles
  bool _moveRight(List<List<int>> grid) {
    bool moved = false;
    for (int i = 0; i < 4; i++) {
      List<int> row = grid[i].where((tile) => tile != 0).toList();
      List<int> newRow = [];

      // Merge adjacent tiles with same value (from right to left)
      for (int j = row.length - 1; j >= 0; j--) {
        if (j > 0 && row[j] == row[j - 1]) {
          int mergedValue = row[j] * 2;
          newRow.insert(0, mergedValue);
          lastScore += mergedValue;
          j--; // Skip previous tile as it's merged
        } else {
          newRow.insert(0, row[j]);
        }
      }

      // Fill remaining spaces with zeros at the beginning
      while (newRow.length < 4) {
        newRow.insert(0, 0);
      }

      // Check if row changed
      if (!_listsEqual(grid[i], newRow)) {
        moved = true;
      }

      grid[i] = newRow;
    }
    return moved;
  }

  /// Moves tiles up and merges matching tiles
  bool _moveUp(List<List<int>> grid) {
    bool moved = false;
    for (int j = 0; j < 4; j++) {
      List<int> column = [];
      for (int i = 0; i < 4; i++) {
        if (grid[i][j] != 0) {
          column.add(grid[i][j]);
        }
      }

      List<int> newColumn = [];

      // Merge adjacent tiles with same value
      for (int i = 0; i < column.length; i++) {
        if (i < column.length - 1 && column[i] == column[i + 1]) {
          int mergedValue = column[i] * 2;
          newColumn.add(mergedValue);
          lastScore += mergedValue;
          i++; // Skip next tile as it's merged
        } else {
          newColumn.add(column[i]);
        }
      }

      // Fill remaining spaces with zeros
      while (newColumn.length < 4) {
        newColumn.add(0);
      }

      // Check if column changed
      List<int> oldColumn = [];
      for (int i = 0; i < 4; i++) {
        oldColumn.add(grid[i][j]);
      }

      if (!_listsEqual(oldColumn, newColumn)) {
        moved = true;
      }

      // Update grid
      for (int i = 0; i < 4; i++) {
        grid[i][j] = newColumn[i];
      }
    }
    return moved;
  }

  /// Moves tiles down and merges matching tiles
  bool _moveDown(List<List<int>> grid) {
    bool moved = false;
    for (int j = 0; j < 4; j++) {
      List<int> column = [];
      for (int i = 0; i < 4; i++) {
        if (grid[i][j] != 0) {
          column.add(grid[i][j]);
        }
      }

      List<int> newColumn = [];

      // Merge adjacent tiles with same value (from bottom to top)
      for (int i = column.length - 1; i >= 0; i--) {
        if (i > 0 && column[i] == column[i - 1]) {
          int mergedValue = column[i] * 2;
          newColumn.insert(0, mergedValue);
          lastScore += mergedValue;
          i--; // Skip previous tile as it's merged
        } else {
          newColumn.insert(0, column[i]);
        }
      }

      // Fill remaining spaces with zeros at the beginning
      while (newColumn.length < 4) {
        newColumn.insert(0, 0);
      }

      // Check if column changed
      List<int> oldColumn = [];
      for (int i = 0; i < 4; i++) {
        oldColumn.add(grid[i][j]);
      }

      if (!_listsEqual(oldColumn, newColumn)) {
        moved = true;
      }

      // Update grid
      for (int i = 0; i < 4; i++) {
        grid[i][j] = newColumn[i];
      }
    }
    return moved;
  }

  /// Adds a random tile (2 or 4) to an empty cell
  void addRandomTile(List<List<int>> grid) {
    List<Point<int>> emptyCells = [];

    // Find all empty cells
    for (int i = 0; i < 4; i++) {
      for (int j = 0; j < 4; j++) {
        if (grid[i][j] == 0) {
          emptyCells.add(Point(i, j));
        }
      }
    }

    // If there are empty cells, add a random tile
    if (emptyCells.isNotEmpty) {
      Point<int> randomCell = emptyCells[_random.nextInt(emptyCells.length)];
      // 90% chance of 2, 10% chance of 4
      grid[randomCell.x][randomCell.y] = _random.nextDouble() < 0.9 ? 2 : 4;
    }
  }

  /// Checks if the game is over (no moves possible)
  bool isGameOver(List<List<int>> grid) {
    // Check if there are any empty cells
    for (int i = 0; i < 4; i++) {
      for (int j = 0; j < 4; j++) {
        if (grid[i][j] == 0) {
          return false;
        }
      }
    }

    // Check if there are any possible merges
    for (int i = 0; i < 4; i++) {
      for (int j = 0; j < 4; j++) {
        int current = grid[i][j];

        // Check right neighbor
        if (j < 3 && grid[i][j + 1] == current) {
          return false;
        }

        // Check bottom neighbor
        if (i < 3 && grid[i + 1][j] == current) {
          return false;
        }
      }
    }

    return true;
  }

  /// Helper method to compare two lists
  bool _listsEqual(List<int> list1, List<int> list2) {
    if (list1.length != list2.length) return false;
    for (int i = 0; i < list1.length; i++) {
      if (list1[i] != list2[i]) return false;
    }
    return true;
  }
}
