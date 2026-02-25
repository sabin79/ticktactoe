import 'dart:collection';
import 'dart:math';

import 'package:flutter/foundation.dart';

enum AIGameToastType { player, ai, draw }

class AIGameProvider extends ChangeNotifier {
  AIGameProvider();

  final TicTacToeAI _aiEngine = TicTacToeAI();
  final Random _random = Random.secure();

  List<String> _board = List.filled(9, '');
  bool _isPlayerTurn = true;
  bool _aiThinking = false;
  bool _gameOver = false;
  String _winner = '';
  int _playerScore = 0;
  int _aiScore = 0;
  int _draws = 0;
  String _difficulty = 'Medium';
  bool _showDifficultySelector = true;

  String? _toastMessage;
  AIGameToastType _toastType = AIGameToastType.draw;
  int _toastCounter = 0;

  bool _disposed = false;

  // Getters
  UnmodifiableListView<String> get board => UnmodifiableListView(_board);
  bool get isPlayerTurn => _isPlayerTurn;
  bool get aiThinking => _aiThinking;
  bool get gameOver => _gameOver;
  String get winner => _winner;
  int get playerScore => _playerScore;
  int get aiScore => _aiScore;
  int get draws => _draws;
  String get difficulty => _difficulty;
  bool get showDifficultySelector => _showDifficultySelector;

  bool get canTapCells => !_gameOver && _isPlayerTurn && !_aiThinking;
  bool canTapCell(int index) => canTapCells && _board[index].isEmpty;

  String? get toastMessage => _toastMessage;
  AIGameToastType get toastType => _toastType;
  int get toastCounter => _toastCounter;

  void clearToast() {
    _toastMessage = null;
  }

  void selectDifficulty(String value) {
    _difficulty = value;
    _showDifficultySelector = false;
    _resetGameState(resetScores: true);
    notifyListeners();
  }

  void openDifficultySelector() {
    _showDifficultySelector = true;
    _resetGameState(resetScores: false);
    notifyListeners();
  }

  void resetGame() {
    _resetGameState(resetScores: false);
    notifyListeners();
  }

  void resetScores() {
    _playerScore = 0;
    _aiScore = 0;
    _draws = 0;
    _resetGameState(resetScores: false);
    notifyListeners();
  }

  void makePlayerMove(int index) {
    if (!canTapCell(index)) return;

    final updated = List<String>.from(_board);
    updated[index] = 'X';
    _board = updated;
    _isPlayerTurn = false;

    if (_checkWinner('X')) {
      _handlePlayerWin();
    } else if (_isBoardFull()) {
      _handleDraw();
    } else {
      _triggerAiMove();
    }

    notifyListeners();
  }

  void _triggerAiMove() {
    _aiThinking = true;
    notifyListeners();

    Future.delayed(Duration(milliseconds: 500 + _random.nextInt(300))).then((_) {
      if (_disposed || _gameOver) {
        if (!_disposed) {
          _aiThinking = false;
          notifyListeners();
        }
        return;
      }

      final move = _aiEngine.getBestMove(List<String>.from(_board), _difficulty, _random);
      if (move == -1) {
        _aiThinking = false;
        if (!_gameOver) {
          _handleDraw();
        }
        notifyListeners();
        return;
      }

      final updated = List<String>.from(_board);
      updated[move] = 'O';
      _board = updated;
      _aiThinking = false;

      if (_checkWinner('O')) {
        _handleAiWin();
      } else if (_isBoardFull()) {
        _handleDraw();
      } else {
        _isPlayerTurn = true;
      }

      notifyListeners();
    });
  }

  void _handlePlayerWin() {
    _gameOver = true;
    _winner = 'X';
    _playerScore++;
    _emitToast('You Won! (Score: $_playerScore-$_aiScore)', AIGameToastType.player);
  }

  void _handleAiWin() {
    _gameOver = true;
    _winner = 'O';
    _aiScore++;
    _emitToast('AI Won! (Score: $_playerScore-$_aiScore)', AIGameToastType.ai);
  }

  void _handleDraw() {
    _gameOver = true;
    _winner = '';
    _draws++;
    _emitToast('Draw! (Score: $_playerScore-$_aiScore)', AIGameToastType.draw);
  }

  void _emitToast(String message, AIGameToastType type) {
    _toastMessage = message;
    _toastType = type;
    _toastCounter++;
    notifyListeners();
  }

  bool _checkWinner(String player) {
    for (final combo in TicTacToeAI.winningCombinations) {
      if (_board[combo[0]] == player &&
          _board[combo[1]] == player &&
          _board[combo[2]] == player) {
        return true;
      }
    }
    return false;
  }

  bool _isBoardFull() => _board.every((cell) => cell.isNotEmpty);

  void _resetGameState({required bool resetScores}) {
    _board = List.filled(9, '');
    _isPlayerTurn = true;
    _aiThinking = false;
    _gameOver = false;
    _winner = '';
    if (resetScores) {
      _playerScore = 0;
      _aiScore = 0;
      _draws = 0;
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

class TicTacToeAI {
  static const List<List<int>> winningCombinations = [
    [0, 1, 2],
    [3, 4, 5],
    [6, 7, 8],
    [0, 3, 6],
    [1, 4, 7],
    [2, 5, 8],
    [0, 4, 8],
    [2, 4, 6],
  ];

  int getBestMove(List<String> board, String difficulty, Random random) {
    final availableMoves = _getAvailableMoves(board);
    if (availableMoves.isEmpty) return -1;

    switch (difficulty) {
      case 'Easy':
        return _getEasyMove(board, availableMoves, random);
      case 'Medium':
        return _getMediumMove(board, availableMoves, random);
      case 'Hard':
        return _getHardMove(board, availableMoves, random);
      case 'Impossible':
        return _getImpossibleMove(board, availableMoves);
      default:
        return _getMediumMove(board, availableMoves, random);
    }
  }

  int _getEasyMove(List<String> board, List<int> moves, Random random) {
    if (random.nextDouble() < 0.7) {
      return moves[random.nextInt(moves.length)];
    }
    return _getSmartMove(board, moves, random);
  }

  int _getMediumMove(List<String> board, List<int> moves, Random random) {
    // Try to win
    for (final move in moves) {
      final testBoard = List<String>.from(board);
      testBoard[move] = 'O';
      if (_checkWinner(testBoard, 'O')) return move;
    }

    // Block player
    for (final move in moves) {
      final testBoard = List<String>.from(board);
      testBoard[move] = 'X';
      if (_checkWinner(testBoard, 'X')) return move;
    }

    return _getMinimaxMove(board, moves, maxDepth: 3, random: random);
  }

  int _getHardMove(List<String> board, List<int> moves, Random random) {
    for (final move in moves) {
      final testBoard = List<String>.from(board);
      testBoard[move] = 'O';
      if (_checkWinner(testBoard, 'O')) return move;
    }

    for (final move in moves) {
      final testBoard = List<String>.from(board);
      testBoard[move] = 'X';
      if (_checkWinner(testBoard, 'X')) return move;
    }

    return _getMinimaxMove(board, moves, maxDepth: 6, random: random);
  }

  int _getImpossibleMove(List<String> board, List<int> moves) {
    int bestMove = moves.first;
    int bestScore = -1000;
    int alpha = -1000;
    int beta = 1000;

    for (final move in moves) {
      final testBoard = List<String>.from(board);
      testBoard[move] = 'O';
      final score = minimax(testBoard, 0, false, alpha, beta, maxDepth: 9);
      if (score > bestScore) {
        bestScore = score;
        bestMove = move;
      }
      alpha = alpha > bestScore ? alpha : bestScore;
      if (beta <= alpha) break;
    }

    return bestMove;
  }

  int _getSmartMove(List<String> board, List<int> moves, Random random) {
    if (moves.contains(4)) return 4;
    const corners = [0, 2, 6, 8];
    for (final corner in corners) {
      if (moves.contains(corner)) return corner;
    }
    return moves[random.nextInt(moves.length)];
  }

  int _getMinimaxMove(List<String> board, List<int> moves, {required int maxDepth, Random? random}) {
    int bestMove = moves.first;
    int bestScore = -1000;

    for (final move in moves) {
      final testBoard = List<String>.from(board);
      testBoard[move] = 'O';
      final score = minimax(testBoard, 0, false, -1000, 1000, maxDepth: maxDepth);
      if (score > bestScore) {
        bestScore = score;
        bestMove = move;
      }
    }

    return bestMove;
  }

  int minimax(List<String> board, int depth, bool isMaximizing, int alpha, int beta, {required int maxDepth}) {
    if (_checkWinner(board, 'O')) return 10 - depth;
    if (_checkWinner(board, 'X')) return depth - 10;
    if (_isBoardFull(board) || depth >= maxDepth) return 0;

    if (isMaximizing) {
      int maxScore = -1000;
      for (final move in _getAvailableMoves(board)) {
        final testBoard = List<String>.from(board);
        testBoard[move] = 'O';
        final score = minimax(testBoard, depth + 1, false, alpha, beta, maxDepth: maxDepth);
        maxScore = score > maxScore ? score : maxScore;
        alpha = alpha > maxScore ? alpha : maxScore;
        if (beta <= alpha) break;
      }
      return maxScore;
    } else {
      int minScore = 1000;
      for (final move in _getAvailableMoves(board)) {
        final testBoard = List<String>.from(board);
        testBoard[move] = 'X';
        final score = minimax(testBoard, depth + 1, true, alpha, beta, maxDepth: maxDepth);
        minScore = score < minScore ? score : minScore;
        beta = beta < minScore ? beta : minScore;
        if (beta <= alpha) break;
      }
      return minScore;
    }
  }

  List<int> _getAvailableMoves(List<String> board) {
    final moves = <int>[];
    for (int i = 0; i < 9; i++) {
      if (board[i].isEmpty) moves.add(i);
    }
    return moves;
  }

  bool _checkWinner(List<String> board, String player) {
    for (final combo in winningCombinations) {
      if (board[combo[0]] == player &&
          board[combo[1]] == player &&
          board[combo[2]] == player) {
        return true;
      }
    }
    return false;
  }

  bool _isBoardFull(List<String> board) => board.every((cell) => cell.isNotEmpty);
}

