import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'services/firebase_service.dart';
import 'screens/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await FirebaseService.instance.init();
  await MobileAds.instance.initialize();
  runApp(const TicTacToeApp());
}

class TicTacToeApp extends StatelessWidget {
  const TicTacToeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tic Tac Toe',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home:  HomeScreen(),
    );
  }
}

/*
  The offline game has been moved to screens/offline_game_screen.dart
  to avoid circular imports with the new Home screen.
*/

class TicTacToeGame extends StatefulWidget {
  const TicTacToeGame({super.key});

  @override
  State<TicTacToeGame> createState() => _TicTacToeGameState();
}

class _TicTacToeGameState extends State<TicTacToeGame> {
  List<String> board = List.filled(9, '');
  bool isXTurn = true;
  String winner = '';
  bool gameOver = false;
  int xScore = 0;
  int oScore = 0;
  int draws = 0;

  final List<List<int>> winningCombinations = const [
    [0, 1, 2],
    [3, 4, 5],
    [6, 7, 8],
    [0, 3, 6],
    [1, 4, 7],
    [2, 5, 8],
    [0, 4, 8],
    [2, 4, 6],
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1a1a2e),
      appBar: AppBar(
        title: const Text(
          'Tic Tac Toe',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF16213e),
        elevation: 0,
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final double maxWidth = constraints.maxWidth;
          final bool isWide = maxWidth >= 700;

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1100),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: isWide ? 32 : 16,
                  vertical: isWide ? 24 : 12,
                ),
                child: isWide
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            flex: 5,
                            child: _buildBoardSection(),
                          ),
                          const SizedBox(width: 24),
                          Expanded(
                            flex: 4,
                            child: _buildRightPanel(),
                          ),
                        ],
                      )
                    : Column(
                        children: [
                          _buildScoreBoard(),
                          const SizedBox(height: 16),
                          _buildPlayerIndicator(),
                          const SizedBox(height: 16),
                          Expanded(child: _buildSquareBoard()),
                          const SizedBox(height: 16),
                          _buildBottomActions(),
                        ],
                      ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildRightPanel() {
    return Column(
      children: [
        _buildScoreBoard(),
        const SizedBox(height: 16),
        _buildPlayerIndicator(),
        const SizedBox(height: 24),
        _buildBottomActions(),
      ],
    );
  }

  Widget _buildBoardSection() {
    return Card(
      color: const Color(0xFF16213e),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 6,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: _buildSquareBoard(),
      ),
    );
  }

  Widget _buildSquareBoard() {
    return Center(
      child: AspectRatio(
        aspectRatio: 1,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final double spacing = constraints.maxWidth >= 400 ? 12 : 8;
            return GridView.builder(
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: spacing,
                mainAxisSpacing: spacing,
              ),
              itemCount: 9,
              itemBuilder: (context, index) => _buildCell(index),
            );
          },
        ),
      ),
    );
  }

  Widget _buildScoreBoard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF16213e),
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildScoreItem('Player X', xScore, Colors.blue),
          _buildScoreItem('Draws', draws, Colors.grey),
          _buildScoreItem('Player O', oScore, Colors.red),
        ],
      ),
    );
  }

  Widget _buildScoreItem(String label, int score, Color color) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: TextStyle(
            color: color,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          score.toString(),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildPlayerIndicator() {
    final Color activeColor = isXTurn ? Colors.blue : Colors.red;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
      decoration: BoxDecoration(
        color: activeColor.withOpacity(0.15),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: activeColor, width: 2),
      ),
      child: Text(
        gameOver
            ? (winner.isEmpty ? "It's a Draw!" : '$winner Wins! 🎉')
            : "Player ${isXTurn ? 'X' : 'O'}'s Turn",
        style: TextStyle(
          color: activeColor,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildBottomActions() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        ElevatedButton.icon(
          onPressed: _resetGame,
          icon: const Icon(Icons.refresh),
          label: const Text('New Game'),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF0f3460),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        ),
        ElevatedButton.icon(
          onPressed: _resetScore,
          icon: const Icon(Icons.delete_outline),
          label: const Text('Reset Score'),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFe94560),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        ),
      ],
    );
  }

  Widget _buildCell(int index) {
    final String value = board[index];
    final bool isX = value == 'X';
    return GestureDetector(
      onTap: () => _makeMove(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        decoration: BoxDecoration(
          color: const Color(0xFF0f3460),
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.25),
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            style: TextStyle(
              fontSize: 100,
              fontWeight: FontWeight.bold,
              color: value.isEmpty ? Colors.transparent : (isX ? Colors.blue : Colors.red),
            ),
          ),
        ),
      ),
    );
  }

  void _makeMove(int index) {
    if (index < 0 || index >= board.length) return;
    if (board[index].isNotEmpty || gameOver) return;

    setState(() {
      board[index] = isXTurn ? 'X' : 'O';

      if (_checkWinner()) {
        winner = isXTurn ? 'X' : 'O';
        gameOver = true;
        if (winner == 'X') {
          xScore++;
        } else {
          oScore++;
        }
        _showGameOverDialog();
      } else if (_isBoardFull()) {
        gameOver = true;
        draws++;
        _showGameOverDialog();
      } else {
        isXTurn = !isXTurn;
      }
    });
  }

  bool _checkWinner() {
    for (final combo in winningCombinations) {
      final String a = board[combo[0]];
      final String b = board[combo[1]];
      final String c = board[combo[2]];
      if (a.isNotEmpty && a == b && b == c) {
        return true;
      }
    }
    return false;
  }

  bool _isBoardFull() => board.every((cell) => cell.isNotEmpty);

  void _resetGame() {
    setState(() {
      board = List.filled(9, '');
      isXTurn = true;
      winner = '';
      gameOver = false;
    });
  }

  void _resetScore() {
    setState(() {
      xScore = 0;
      oScore = 0;
      draws = 0;
      _resetGame();
    });
  }

  void _showGameOverDialog() {
    Future.delayed(const Duration(milliseconds: 350), () {
      if (!mounted) return;
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          backgroundColor: const Color(0xFF16213e),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(
            winner.isEmpty ? "It's a Draw!" : '$winner Wins! 🎉',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: winner == 'X'
                  ? Colors.blue
                  : winner == 'O'
                      ? Colors.red
                      : Colors.grey,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (winner.isNotEmpty)
                Icon(
                  Icons.emoji_events,
                  size: 72,
                  color: winner == 'X' ? Colors.blue : Colors.red,
                ),
              const SizedBox(height: 16),
              Text(
                'Score: X - $xScore | O - $oScore | Draws - $draws',
                style: const TextStyle(color: Colors.white, fontSize: 16),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                _resetGame();
              },
              child: const Text(
                'Play Again',
                style: TextStyle(color: Colors.white, fontSize: 16),
              ),
            ),
          ],
        ),
      );
    });
  }
}
