import 'package:shared_preferences/shared_preferences.dart';
import 'dart:math';
import '../services/firebase_service.dart';

class GameState {
  List<List<int>> grid = List.generate(4, (_) => List.filled(4, 0));
  int score = 0;
  int bestScore = 0;
  bool isGameOver = false;
  final Random _random = Random();

  /// Initializes a new game
  void startNewGame() {
    grid = List.generate(4, (_) => List.filled(4, 0));
    score = 0;
    isGameOver = false;
    
    // Add two initial tiles
    _addRandomTile();
    _addRandomTile();
  }

  /// Adds a random tile to an empty cell
  void _addRandomTile() {
    List<Point<int>> emptyCells = [];
    
    for (int i = 0; i < 4; i++) {
      for (int j = 0; j < 4; j++) {
        if (grid[i][j] == 0) {
          emptyCells.add(Point(i, j));
        }
      }
    }
    
    if (emptyCells.isNotEmpty) {
      Point<int> randomCell = emptyCells[_random.nextInt(emptyCells.length)];
      grid[randomCell.x][randomCell.y] = _random.nextDouble() < 0.9 ? 2 : 4;
    }
  }

  /// Updates the best score if current score is higher
  void updateBestScore() {
    if (score > bestScore) {
      bestScore = score;
      // Save locally only to avoid excessive Firestore writes during game
      SharedPreferences.getInstance().then((prefs) {
        prefs.setInt('best_score', bestScore);
      });
    }
  }

  /// Loads the best score from shared preferences and Firebase
  Future<void> loadBestScore() async {
    try {
      // Try loading from Firebase first if logged in
      final firebaseScore = await FirebaseService().getBestScore();
      if (firebaseScore > 0) {
        bestScore = firebaseScore;
        // Sync to local prefs
        final prefs = await SharedPreferences.getInstance();
        await prefs.setInt('best_score', bestScore);
        return;
      }

      // Fallback to local prefs
      final prefs = await SharedPreferences.getInstance();
      bestScore = prefs.getInt('best_score') ?? 0;
    } catch (e) {
      bestScore = 0;
    }
  }

  /// Saves the best score to shared preferences and Firebase
  Future<void> saveBestScore() async {
    try {
      // Save locally
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('best_score', bestScore);

      // Save to Firebase
      await FirebaseService().saveBestScore(bestScore);
    } catch (e) {
      // Handle error silently
    }
  }
}

