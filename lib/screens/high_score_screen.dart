import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/firebase_service.dart';

/// Screen that shows the saved best score for 2048.
class HighScoreScreen extends StatefulWidget {
  const HighScoreScreen({super.key});

  @override
  State<HighScoreScreen> createState() => _HighScoreScreenState();
}

class _HighScoreScreenState extends State<HighScoreScreen> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('High Score'),
        centerTitle: true,
      ),
      body: StreamBuilder<Map<String, dynamic>?>(
        stream: FirebaseService().getPlayerStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(
                child: CircularProgressIndicator(
                    color: theme.colorScheme.primary));
          }

          final data = snapshot.data;
          final bestScore = data?['bestScore'] ?? 0;

          String lastPlayedStr = 'Never';
          if (data != null && data['last_played'] != null) {
            final timestamp = (data['last_played'] as Timestamp).toDate();
            // Format to YYYY-MM-DD HH:MM
            lastPlayedStr = timestamp.toString().substring(0, 16);
          }

          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Best Score',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.black : Colors.brown,
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 16,
                  ),
                  decoration: BoxDecoration(
                    color: isDark ? theme.colorScheme.primary : Colors.brown,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    bestScore.toString(),
                    style: TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.black : Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Last Played: $lastPlayedStr',
                  style: TextStyle(
                    fontSize: 16,
                    color: isDark ? Colors.black : Colors.brown[700],
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
