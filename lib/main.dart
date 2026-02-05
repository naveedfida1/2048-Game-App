import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';
import 'game/game_logic.dart';
import 'game/game_state.dart';
import 'widgets/game_board.dart';
import 'widgets/score_display.dart';
import 'screens/home_screen.dart';
import 'screens/high_score_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';
import 'screens/signup_screen.dart';
import 'services/theme_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    if (kIsWeb) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    } else {
      await Firebase.initializeApp();
    }
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    runApp(
      ChangeNotifierProvider(
        create: (_) => ThemeProvider(),
        child: const MaterialApp(
          debugShowCheckedModeBanner: false,
          home: Game2048App(),
        ),
      ),
    );
  } catch (e) {
    runApp(MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Text(
              'Firebase Initialization Error:\n$e\n\nPlease ensure you have updated lib/firebase_options.dart with your actual Firebase keys.',
              style: const TextStyle(color: Colors.red, fontSize: 18),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    ));
  }
}

class Game2048App extends StatelessWidget {
  const Game2048App({super.key});

  // Light theme definition
  static final ThemeData lightTheme = ThemeData(
    primarySwatch: Colors.brown,
    useMaterial3: true,
    scaffoldBackgroundColor: const Color.fromARGB(255, 245, 220, 190),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.brown,
      foregroundColor: Colors.white,
      centerTitle: true,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.brown,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    ),
    colorScheme: ColorScheme.fromSeed(
      seedColor: Colors.brown,
      brightness: Brightness.light,
      primary: Colors.brown,
      onPrimary: Colors.white,
      surface: const Color.fromARGB(255, 245, 220, 190),
    ),
    textTheme: const TextTheme(
      headlineLarge:
          TextStyle(color: Colors.brown, fontWeight: FontWeight.bold),
      headlineMedium:
          TextStyle(color: Colors.brown, fontWeight: FontWeight.bold),
      bodyLarge: TextStyle(color: Colors.brown),
      bodyMedium: TextStyle(color: Colors.brown),
    ),
    iconTheme: const IconThemeData(color: Colors.brown),
    fontFamily: 'Roboto',
  );

  // Dark theme definition - Purple/Violet theme
  static final ThemeData darkTheme = ThemeData(
    primarySwatch: Colors.deepPurple,
    useMaterial3: true,
    scaffoldBackgroundColor: const Color(0xFF5D5678),
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFF5D5678),
      foregroundColor: Color(0xFFE8E4F0),
      centerTitle: true,
      elevation: 0,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF8B7FAD),
        foregroundColor: Colors.black,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    ),
    colorScheme: const ColorScheme.dark(
      primary: Color(0xFFA99FC7), // Light lavender
      secondary: Color(0xFFB8B0D0), // Lighter purple
      surface: Color(0xFF6B6488), // Purple surface
      onPrimary: Color(0xFF2D2540),
      onSecondary: Color(0xFF2D2540),
      onSurface: Color(0xFFE8E4F0),
      error: Color(0xFFCF6679),
    ),
    cardTheme: const CardThemeData(
      color: Color(0xFF6B6488),
      elevation: 4,
      shadowColor: Color.fromRGBO(0, 0, 0, 0.2),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(8)),
      ),
    ),
    dividerColor: const Color(0xFF7A7399),
    textTheme: const TextTheme(
      headlineLarge:
          TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
      headlineMedium:
          TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
      bodyLarge: TextStyle(color: Colors.black),
      bodyMedium: TextStyle(color: Colors.black),
    ),
    iconTheme: const IconThemeData(color: Colors.black),
    fontFamily: 'Roboto',
  );

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return MaterialApp(
          title: '2048',
          debugShowCheckedModeBanner: false,
          theme: lightTheme,
          darkTheme: darkTheme,
          themeMode:
              themeProvider.isDarkMode ? ThemeMode.dark : ThemeMode.light,
          home: const SplashScreen(),
          routes: {
            '/login': (_) => const LoginScreen(),
            '/signup': (_) => const SignupScreen(),
            '/home': (_) => const HomeScreen(),
            '/game': (_) => const Game2048Screen(),
            '/high-score': (_) => const HighScoreScreen(),
            '/settings': (_) => const SettingsScreen(),
          },
        );
      },
    );
  }
}

class Game2048Screen extends StatefulWidget {
  const Game2048Screen({super.key});

  @override
  State<Game2048Screen> createState() => _Game2048ScreenState();
}

class _Game2048ScreenState extends State<Game2048Screen> {
  late GameState gameState;
  final GameLogic gameLogic = GameLogic();
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    gameState = GameState();
    _initializeGame();
  }

  Future<void> _initializeGame() async {
    await gameState.loadBestScore();
    if (mounted) {
      setState(() {
        gameState.startNewGame();
      });
    }
  }

  Future<void> _showQuitDialog() async {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final shouldQuit = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark
            ? const Color(0xFF5D5678)
            : const Color.fromARGB(255, 246, 209, 176),
        title: Text('Quit Game?',
            style: TextStyle(
              color: isDark ? Colors.black : Colors.brown,
              fontWeight: FontWeight.bold,
            )),
        content: Text(
          'Do you want to quit? Your best score will be saved.',
          style: TextStyle(color: isDark ? Colors.black : Colors.brown),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text('No',
                style: TextStyle(color: isDark ? Colors.black : Colors.brown)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.brown,
              foregroundColor: isDark ? Colors.black : Colors.white,
            ),
            child: const Text('Yes'),
          ),
        ],
      ),
    );

    if (shouldQuit == true) {
      gameState.updateBestScore(); // Updates local and triggers local save
      await gameState.saveBestScore(); // Force cloud sync
      if (mounted) {
        Navigator.of(context).pop();
      }
    }
  }

  void _handleMove(Direction direction) {
    if (gameState.isGameOver) return;

    final moved = gameLogic.moveTiles(gameState.grid, direction);

    if (moved) {
      setState(() {
        gameState.score += gameLogic.lastScore;
        gameLogic.addRandomTile(gameState.grid);
        gameState.updateBestScore();

        if (gameLogic.isGameOver(gameState.grid)) {
          gameState.isGameOver = true;
          gameState.saveBestScore(); // Sync to Firebase on game over
        }
      });
    }
  }

  void _handleSwipe(Direction direction) {
    _handleMove(direction);
  }

  KeyEventResult _handleKeyPress(FocusNode node, KeyEvent event) {
    if (event is KeyDownEvent) {
      final key = event.logicalKey;
      if (key == LogicalKeyboardKey.arrowUp) {
        _handleMove(Direction.up);
        return KeyEventResult.handled;
      } else if (key == LogicalKeyboardKey.arrowDown) {
        _handleMove(Direction.down);
        return KeyEventResult.handled;
      } else if (key == LogicalKeyboardKey.arrowLeft) {
        _handleMove(Direction.left);
        return KeyEventResult.handled;
      } else if (key == LogicalKeyboardKey.arrowRight) {
        _handleMove(Direction.right);
        return KeyEventResult.handled;
      }
    }
    return KeyEventResult.ignored;
  }

  void _restartGame() {
    setState(() {
      gameState.startNewGame();
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Request focus when widget is built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();
    });

    return Focus(
      autofocus: true,
      focusNode: _focusNode,
      onKeyEvent: _handleKeyPress,
      child: PopScope(
        canPop: false,
        onPopInvoked: (didPop) {
          if (didPop) return;
          _showQuitDialog();
        },
        child: Scaffold(
          // backgroundColor handled by theme
          appBar: AppBar(
            // backgroundColor handled by theme
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: _showQuitDialog,
            ),
            title: const Text('2048'),
            centerTitle: true,
            // foregroundColor handled by theme
          ),
          body: SafeArea(
            child: Stack(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      // Header with title and scores
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Flexible(
                                child: Text(
                                  '2048',
                                  style: TextStyle(
                                    fontSize: 48,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF776E65),
                                  ),
                                ),
                              ),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  ScoreDisplay(
                                    label: 'SCORE',
                                    score: gameState.score,
                                  ),
                                  const SizedBox(width: 8),
                                  ScoreDisplay(
                                    label: 'BEST',
                                    score: gameState.bestScore,
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Join the numbers and get to the 2048 tile!',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.brown[700],
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Use arrow keys or swipe to play',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.brown[600],
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Action buttons
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          ElevatedButton(
                            onPressed: _restartGame,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.brown,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 12,
                              ),
                            ),
                            child: const Text('New Game'),
                          ),
                          const SizedBox(width: 16),
                          ElevatedButton(
                            onPressed: _showQuitDialog,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.brown,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 12,
                              ),
                            ),
                            child: const Text('Quit Game'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Game board
                      Expanded(
                        child: Center(
                          child: GameBoard(
                            grid: gameState.grid,
                            onSwipe: _handleSwipe,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Game over overlay
                if (gameState.isGameOver)
                  Container(
                    color: Colors.black54,
                    child: Center(
                      child: Card(
                        color: Theme.of(context).brightness == Brightness.dark
                            ? const Color(0xFF5D5678)
                            : Colors.white,
                        child: Padding(
                          padding: const EdgeInsets.all(24.0),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Game Over!',
                                style: TextStyle(
                                  fontSize: 32,
                                  fontWeight: FontWeight.bold,
                                  color: Theme.of(context).brightness ==
                                          Brightness.dark
                                      ? Colors.black
                                      : Colors.brown,
                                ),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'Final Score: ${gameState.score}',
                                style: TextStyle(
                                  fontSize: 18,
                                  color: Theme.of(context).brightness ==
                                          Brightness.dark
                                      ? Colors.black
                                      : Colors.brown,
                                ),
                              ),
                              const SizedBox(height: 24),
                              ElevatedButton(
                                onPressed: () {
                                  setState(() {
                                    _restartGame();
                                  });
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.brown,
                                  foregroundColor:
                                      Theme.of(context).brightness ==
                                              Brightness.dark
                                          ? Colors.black
                                          : Colors.white,
                                ),
                                child: const Text('Try Again'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
