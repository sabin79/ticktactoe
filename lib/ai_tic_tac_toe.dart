import 'dart:math';
import 'package:flutter/material.dart';

class AITicTacToe extends StatefulWidget {
  const AITicTacToe({super.key});

  @override
  State<AITicTacToe> createState() => _AITicTacToeState();
}

class _AITicTacToeState extends State<AITicTacToe> {
  List<String> board = List.filled(9, '');
  bool isPlayerTurn = true;
  String winner = '';
  bool gameOver = false;
  final Random random = Random();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tic Tac Toe - vs AI'),
      ),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            gameOver
                ? (winner.isEmpty
                    ? 'Draw!'
                    : winner == 'X'
                        ? 'You Win! 🎉'
                        : 'AI Wins! 🤖')
                : isPlayerTurn
                    ? 'Your Turn (X)'
                    : 'AI is thinking...',
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.all(20),
            child: AspectRatio(
              aspectRatio: 1,
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                ),
                itemCount: 9,
                itemBuilder: (context, index) {
                  return Card(
                    elevation: 5,
                    color: board[index] == 'X'
                        ? Colors.blue.shade100
                        : board[index] == 'O'
                            ? Colors.red.shade100
                            : Colors.white,
                    child: InkWell(
                      onTap: () => _playerMove(index),
                      child: Center(
                        child: Text(
                          board[index],
                          style: TextStyle(
                            fontSize: 48,
                            fontWeight: FontWeight.bold,
                            color: board[index] == 'X' ? Colors.blue : Colors.red,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          ElevatedButton(
            onPressed: _resetGame,
            child: const Text('New Game'),
          ),
        ],
      ),
    );
  }

  void _playerMove(int index) {
    if (board[index].isEmpty && !gameOver && isPlayerTurn) {
      setState(() {
        board[index] = 'X';
        if (_checkWinner('X')) {
          winner = 'X';
          gameOver = true;
        } else if (_isBoardFull()) {
          gameOver = true;
        } else {
          isPlayerTurn = false;
          _aiMove();
        }
      });
    }
  }

  void _aiMove() {
    Future.delayed(const Duration(milliseconds: 500), () {
      if (gameOver) return;
      final int move = _getBestMove();
      setState(() {
        board[move] = 'O';
        if (_checkWinner('O')) {
          winner = 'O';
          gameOver = true;
        } else if (_isBoardFull()) {
          gameOver = true;
        } else {
          isPlayerTurn = true;
        }
      });
    });
  }

  int _getBestMove() {
    // Try to win
    for (int i = 0; i < 9; i++) {
      if (board[i].isEmpty) {
        board[i] = 'O';
        if (_checkWinner('O')) {
          board[i] = '';
          return i;
        }
        board[i] = '';
      }
    }
    // Block player
    for (int i = 0; i < 9; i++) {
      if (board[i].isEmpty) {
        board[i] = 'X';
        if (_checkWinner('X')) {
          board[i] = '';
          return i;
        }
        board[i] = '';
      }
    }
    if (board[4].isEmpty) return 4; // center
    final List<int> corners = [0, 2, 6, 8];
    final List<int> availableCorners = corners.where((i) => board[i].isEmpty).toList();
    if (availableCorners.isNotEmpty) {
      return availableCorners[random.nextInt(availableCorners.length)];
    }
    final List<int> available = [
      for (int i = 0; i < 9; i++) if (board[i].isEmpty) i
    ];
    return available[random.nextInt(available.length)];
  }

  bool _checkWinner(String player) {
    for (int i = 0; i < 3; i++) {
      if (board[i * 3] == player &&
          board[i * 3 + 1] == player &&
          board[i * 3 + 2] == player) {
        return true;
      }
    }
    for (int i = 0; i < 3; i++) {
      if (board[i] == player &&
          board[i + 3] == player &&
          board[i + 6] == player) {
        return true;
      }
    }
    if (board[0] == player && board[4] == player && board[8] == player) {
      return true;
    }
    if (board[2] == player && board[4] == player && board[6] == player) {
      return true;
    }
    return false;
  }

  bool _isBoardFull() => board.every((cell) => cell.isNotEmpty);

  void _resetGame() {
    setState(() {
      board = List.filled(9, '');
      isPlayerTurn = true;
      winner = '';
      gameOver = false;
    });
  }
}


