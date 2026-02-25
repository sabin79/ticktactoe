import 'dart:math';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/foundation.dart';

class FirebaseService {
  FirebaseService._();
  static final FirebaseService instance = FirebaseService._();

  bool _initialized = false;

  // Explicit RTDB URL (region: asia-southeast1). Update if your DB URL differs.
  static const String databaseUrl =
      'https://tic-tae-toe-ff190-default-rtdb.asia-southeast1.firebasedatabase.app';

  Future<void> init() async {
    if (_initialized) return;
    await Firebase.initializeApp();
    _initialized = true;
  }

  DatabaseReference get _gamesRef => FirebaseDatabase.instanceFor(
        app: Firebase.app(),
        databaseURL: databaseUrl,
      ).ref('games');

  // Generates a random 6-character alphanumeric uppercase code
  String generateGameCode() {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    final rand = Random.secure();
    return List.generate(6, (_) => chars[rand.nextInt(chars.length)]).join();
  }

  Future<String> createGame(String userId, String playerName) async {
    String code;
    // ensure uniqueness by retrying a few times
    for (int i = 0; i < 5; i++) {
      code = generateGameCode();
      final existing = await _gamesRef.child(code).get().timeout(
            const Duration(seconds: 8),
            onTimeout: () => throw Exception('Timeout contacting database'),
          );
      if (!existing.exists) {
        await _gamesRef.child(code).set({
          'gameCode': code,
          'board': List.filled(9, ''),
          'currentPlayer': 'X',
          'players': {
            'playerX': userId,
            'playerO': null,
            'playerXName': playerName,
            'playerOName': '',
          },
          'winner': '',
          'status': 'waiting',
          'updatedAt': ServerValue.timestamp,
        }).timeout(
              const Duration(seconds: 8),
              onTimeout: () => throw Exception('Timeout writing to database'),
            );
        return code;
      }
    }
    throw Exception('Unable to create unique game code');
  }

  Future<void> joinGame(String code, String userId, String playerName) async {
    final ref = _gamesRef.child(code);
    final snap = await ref.get();
    if (!snap.exists) {
      throw Exception('Game code not found');
    }
    final map = snap.value as Map<dynamic, dynamic>;
    final players = (map['players'] as Map).map((k, v) => MapEntry(k.toString(), v));
    if (players['playerO'] != null && players['playerO'].toString().isNotEmpty) {
      throw Exception('Game already has two players');
    }
    await ref.update({
      'players/playerO': userId,
      'players/playerOName': playerName,
      'status': 'playing',
      'updatedAt': ServerValue.timestamp,
    });
  }

  Stream<DatabaseEvent> gameStream(String code) {
    return _gamesRef.child(code).onValue;
  }
}



