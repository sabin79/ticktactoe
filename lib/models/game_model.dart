class GameModel {
  final String gameCode;
  final List<String> board;
  final String currentPlayer; // 'X' or 'O'
  final String? playerX;
  final String? playerO;
  final String winner; // '', 'X', 'O', 'draw'
  final String status; // 'waiting' | 'playing' | 'finished'

  GameModel({
    required this.gameCode,
    required this.board,
    required this.currentPlayer,
    required this.playerX,
    required this.playerO,
    required this.winner,
    required this.status,
  });

  factory GameModel.fromMap(Map<dynamic, dynamic> map) {
    final players = (map['players'] as Map?) ?? {};
    final boardRaw = (map['board'] as List?) ?? List.filled(9, '');
    return GameModel(
      gameCode: (map['gameCode'] ?? '').toString(),
      board: boardRaw.map((e) => (e ?? '').toString()).toList().cast<String>(),
      currentPlayer: (map['currentPlayer'] ?? 'X').toString(),
      playerX: players['playerX']?.toString(),
      playerO: players['playerO']?.toString(),
      winner: (map['winner'] ?? '').toString(),
      status: (map['status'] ?? 'waiting').toString(),
    );
  }
}



