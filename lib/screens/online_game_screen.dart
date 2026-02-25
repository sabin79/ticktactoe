import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../services/firebase_service.dart';

class OnlineGameScreen extends StatefulWidget {
  final String gameCode;
  final String userId;
  final bool isX;
  final String playerName;
  const OnlineGameScreen({super.key, required this.gameCode, required this.userId, required this.isX, required this.playerName});

  @override
  State<OnlineGameScreen> createState() => _OnlineGameScreenState();
}

class _OnlineGameScreenState extends State<OnlineGameScreen> {
  late final DatabaseReference ref;
  List<String> board = List.filled(9, '');
  String currentPlayer = 'X';
  String winner = '';
  String status = 'waiting';
  String xName = 'Player X';
  String oName = 'Player O';
  String previousWinner = '';
  int myWins = 0;
  int opponentWins = 0;
  int draws = 0;

  @override
  void initState() {
    super.initState();
    ref = FirebaseDatabase.instanceFor(
      app: Firebase.app(),
      databaseURL: FirebaseService.databaseUrl,
    ).ref('games/${widget.gameCode}');
    FirebaseService.instance.init();
    ref.onValue.listen((event) {
      final map = (event.snapshot.value as Map?) ?? {};
      final List<dynamic> raw = (map['board'] as List?) ?? List.filled(9, '');
      final String newWinner = (map['winner'] ?? '').toString();
      final String newStatus = (map['status'] ?? 'waiting').toString();
      
      setState(() {
        board = raw.map((e) => (e ?? '').toString()).toList().cast<String>();
        currentPlayer = (map['currentPlayer'] ?? 'X').toString();
        winner = newWinner;
        status = newStatus;
        final players = (map['players'] as Map?) ?? {};
        xName = (players['playerXName'] ?? 'Player X').toString();
        oName = (players['playerOName'] ?? 'Player O').toString();
      });

      // Show toast when game finishes
      if (newStatus == 'finished' && newWinner != previousWinner) {
        previousWinner = newWinner;
        if (newWinner.isNotEmpty) {
          final bool iWon = (widget.isX && newWinner == 'X') || (!widget.isX && newWinner == 'O');
          if (iWon) {
            myWins++;
            _showToast('You Won! (Score: $myWins-$opponentWins)');
          } else {
            opponentWins++;
            _showToast('${widget.isX ? oName : xName} Won! (Score: $myWins-$opponentWins)');
          }
        } else {
          draws++;
          _showToast('Draw! (Score: $myWins-$opponentWins)');
        }
      }
    });
  }

  bool get isMyTurn => (widget.isX ? 'X' : 'O') == currentPlayer;

  Future<void> _makeMove(int index) async {
    if (winner.isNotEmpty || status != 'playing') return;
    if (!isMyTurn) return;
    if (board[index].isNotEmpty) return;

    final nextBoard = List<String>.from(board);
    nextBoard[index] = widget.isX ? 'X' : 'O';

    final hasWin = _checkWinner(nextBoard);
    final isDraw = !hasWin && nextBoard.every((c) => c.isNotEmpty);

    await ref.update({
      'board': nextBoard,
      'currentPlayer': widget.isX ? 'O' : 'X',
      'winner': hasWin ? (widget.isX ? 'X' : 'O') : (isDraw ? 'draw' : ''),
      'status': (hasWin || isDraw) ? 'finished' : 'playing',
      'updatedAt': ServerValue.timestamp,
    });
  }

  bool _checkWinner(List<String> b) {
    const combos = [
      [0, 1, 2],
      [3, 4, 5],
      [6, 7, 8],
      [0, 3, 6],
      [1, 4, 7],
      [2, 5, 8],
      [0, 4, 8],
      [2, 4, 6],
    ];
    for (final c in combos) {
      final a = b[c[0]];
      final d = b[c[1]];
      final e = b[c[2]];
      if (a.isNotEmpty && a == d && d == e) return true;
    }
    return false;
  }

  Future<void> _playAgain() async {
    previousWinner = '';
    await ref.update({
      'board': List.filled(9, ''),
      'currentPlayer': 'X',
      'winner': '',
      'status': 'playing',
      'updatedAt': ServerValue.timestamp,
    });
  }

  void _showToast(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              message.contains('You Won')
                  ? Icons.emoji_events
                  : message.contains('Draw')
                      ? Icons.handshake
                      : Icons.sentiment_dissatisfied,
              color: Colors.white,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: message.contains('You Won')
            ? Colors.blue
            : message.contains('Draw')
                ? Colors.grey
                : Colors.red,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Color primary = const Color(0xFF1a1a2e);
    final Color panel = const Color(0xFF16213e);
    final Color accentX = Colors.blue;
    final Color accentO = Colors.red;

    return Scaffold(
      backgroundColor: primary,
      appBar: AppBar(
        backgroundColor: panel,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(
          '${widget.isX ? xName : oName} vs ${widget.isX ? oName : xName}',
          style: const TextStyle(color: Colors.white),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Center(
              child: Text(
                status == 'playing'
                    ? (isMyTurn ? 'Your Turn' : "${widget.isX ? oName : xName}'s Turn")
                    : status == 'waiting'
                        ? 'Waiting...'
                        : 'Finished',
                style: const TextStyle(color: Colors.white70),
              ),
            ),
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: AspectRatio(
                  aspectRatio: 1,
                  child: GridView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                    ),
                    itemCount: 9,
                    itemBuilder: (context, index) {
                      final value = board[index];
                      return GestureDetector(
                        onTap: () => _makeMove(index),
                        child: Container(
                          decoration: BoxDecoration(
                            color: panel,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.2),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Center(
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 200),
                              transitionBuilder: (child, animation) {
                                return ScaleTransition(
                                  scale: animation,
                                  child: child,
                                );
                              },
                              child: Text(
                                value,
                                key: ValueKey('$value-$index'),
                                style: TextStyle(
                                  fontSize: 64,
                                  fontWeight: FontWeight.bold,
                                  color: value == 'X'
                                      ? accentX
                                      : value == 'O'
                                          ? accentO
                                          : Colors.transparent,
                                ),
                              )
                                  .animate(target: value.isEmpty ? 0 : 1)
                                  .scale(delay: 50.ms, duration: 200.ms, curve: Curves.elasticOut)
                                  .fadeIn(duration: 150.ms),
                            ),
                          ),
                        )
                            .animate()
                            .scale(delay: (index * 30).ms, duration: 300.ms, curve: Curves.easeOut)
                            .fadeIn(delay: (index * 30).ms),
                      );
                    },
                  ),
                ),
              ),
            ),
            // Score Board
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: panel,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Column(
                    children: [
                      Text(
                        'You',
                        style: TextStyle(
                          color: widget.isX ? accentX : accentO,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        myWins.toString(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  Column(
                    children: [
                      const Text(
                        'Draws',
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        draws.toString(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  Column(
                    children: [
                      Text(
                        widget.isX ? oName : xName,
                        style: TextStyle(
                          color: widget.isX ? accentO : accentX,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        opponentWins.toString(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            )
                .animate()
                .fadeIn(duration: 300.ms)
                .slideY(begin: -0.2),
            const SizedBox(height: 16),
            if (status == 'finished')
              ElevatedButton.icon(
                onPressed: _playAgain,
                icon: const Icon(Icons.refresh),
                label: const Text('Play Again'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF16c79a),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              )
                  .animate()
                  .fadeIn(duration: 300.ms)
                  .scale(delay: 100.ms, duration: 300.ms),
            if (status == 'finished') const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: (status == 'finished') ? _playAgain : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0f3460),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: const Text('New Game'),
                  )
                      .animate()
                      .fadeIn(duration: 300.ms)
                      .slideX(begin: -0.2),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFe94560),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: const Text('Leave Game'),
                  )
                      .animate()
                      .fadeIn(duration: 300.ms)
                      .slideX(begin: 0.2),
                ),
              ],
            ),
            if (status == 'finished') ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0f3460),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        winner == 'draw' ? 'Draw' : (winner == 'X' ? xName : oName) + ' wins',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFe94560),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        winner == 'draw'
                            ? 'Draw'
                            : (winner == 'X' ? oName : xName) + ' loses',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}


