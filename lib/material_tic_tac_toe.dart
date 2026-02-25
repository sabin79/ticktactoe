import 'package:flutter/material.dart';

class MaterialTicTacToe extends StatefulWidget {
  const MaterialTicTacToe({super.key});

  @override
  State<MaterialTicTacToe> createState() => _MaterialTicTacToeState();
}

class _MaterialTicTacToeState extends State<MaterialTicTacToe> {
  List<String> board = List.filled(9, '');
  bool isXTurn = true;
  String winner = '';
  bool gameOver = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tic Tac Toe'),
        centerTitle: true,
      ),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            gameOver
                ? (winner.isEmpty ? 'Draw!' : '$winner Wins!')
                : 'Turn: ${isXTurn ? 'X' : 'O'}',
            style: Theme.of(context).textTheme.headlineMedium,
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
                    child: InkWell(
                      onTap: () => _makeMove(index),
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
            child: const Text('Reset Game'),
          ),
        ],
      ),
    );
  }

  void _makeMove(int index) {
    if (board[index].isEmpty && !gameOver) {
      setState(() {
        board[index] = isXTurn ? 'X' : 'O';
        _checkGameState();
        if (!gameOver) {
          isXTurn = !isXTurn;
        }
      });
    }
  }

  void _checkGameState() {
    for (int i = 0; i < 3; i++) {
      if (board[i * 3].isNotEmpty &&
          board[i * 3] == board[i * 3 + 1] &&
          board[i * 3 + 1] == board[i * 3 + 2]) {
        _setWinner(board[i * 3]);
        return;
      }
      if (board[i].isNotEmpty &&
          board[i] == board[i + 3] &&
          board[i + 3] == board[i + 6]) {
        _setWinner(board[i]);
        return;
      }
    }
    if (board[0].isNotEmpty && board[0] == board[4] && board[4] == board[8]) {
      _setWinner(board[0]);
      return;
    }
    if (board[2].isNotEmpty && board[2] == board[4] && board[4] == board[6]) {
      _setWinner(board[2]);
      return;
    }
    if (board.every((cell) => cell.isNotEmpty)) {
      setState(() {
        gameOver = true;
      });
    }
  }

  void _setWinner(String player) {
    setState(() {
      winner = player;
      gameOver = true;
    });
  }

  void _resetGame() {
    setState(() {
      board = List.filled(9, '');
      isXTurn = true;
      winner = '';
      gameOver = false;
    });
  }
}


