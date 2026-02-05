import 'package:flutter/material.dart';

/// Simple home screen for the 2048 game
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() {
    return _HomeScreenState();
  }
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 180,
                  height: 110,
                  decoration: BoxDecoration(
                    color: isDark
                        ? theme.colorScheme.surface
                        : const Color(0xFFBBADA0),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: Text(
                      '2048',
                      style: TextStyle(
                        fontSize: 40,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.black : const Color(0xFFFAF8EF),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 40),
                Text(
                  'Join the numbers and get to the 2048 tile!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: isDark ? Colors.black : Colors.brown[700],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Use arrow keys to play',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark ? Colors.black : Colors.brown[600],
                    fontStyle: FontStyle.italic,
                  ),
                ),
                const SizedBox(height: 48),

                // Start Game button
                _HomeButton(
                  label: 'Start Game',
                  onPressed: () {
                    Navigator.of(context).pushNamed('/game');
                  },
                ),
                const SizedBox(height: 20),

                // Settings button
                _HomeButton(
                  label: 'Settings',
                  onPressed: () {
                    Navigator.of(context).pushNamed('/settings');
                  },
                ),
                const SizedBox(height: 20),

                // High Score button
                _HomeButton(
                  label: 'High Score',
                  onPressed: () {
                    Navigator.of(context).pushNamed('/high-score');
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HomeButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;

  const _HomeButton({
    required this.label,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: isDark ? theme.colorScheme.surface : Colors.brown,
          foregroundColor: isDark ? Colors.black : Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        onPressed: onPressed,
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
