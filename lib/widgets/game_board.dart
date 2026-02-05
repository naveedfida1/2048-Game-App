import 'package:flutter/material.dart';
import '../game/game_logic.dart';
import 'tile_widget.dart';

/// GameBoard widget displays the 4x4 grid and handles swipe gestures
class GameBoard extends StatefulWidget {
  final List<List<int>> grid;
  final Function(Direction) onSwipe;

  const GameBoard({
    super.key,
    required this.grid,
    required this.onSwipe,
  });

  @override
  State<GameBoard> createState() => _GameBoardState();
}

class _GameBoardState extends State<GameBoard> {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onVerticalDragEnd: (details) {
        if (details.primaryVelocity != null) {
          if (details.primaryVelocity! < -500) {
            widget.onSwipe(Direction.up);
          } else if (details.primaryVelocity! > 500) {
            widget.onSwipe(Direction.down);
          }
        }
      },
      onHorizontalDragEnd: (details) {
        if (details.primaryVelocity != null) {
          if (details.primaryVelocity! < -500) {
            widget.onSwipe(Direction.left);
          } else if (details.primaryVelocity! > 500) {
            widget.onSwipe(Direction.right);
          }
        }
      },
      child: Container(
        width: 320,
        height: 320,
        decoration: BoxDecoration(
          color: isDark ? Colors.black : const Color(0xFFBBADA0),
          borderRadius: BorderRadius.circular(8),
        ),
        padding: const EdgeInsets.all(8),
        child: GridView.builder(
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
          ),
          itemCount: 16,
          itemBuilder: (context, index) {
            int row = index ~/ 4;
            int col = index % 4;
            int value = widget.grid[row][col];
            return TileWidget(value: value);
          },
        ),
      ),
    );
  }
}
