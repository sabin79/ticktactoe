import 'package:flutter/material.dart';
import 'create_game_screen.dart';
import 'join_game_screen.dart';

class OnlineLobbyScreen extends StatelessWidget {
  const OnlineLobbyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1a1a2e),
      appBar: AppBar(
        backgroundColor: const Color(0xFF16213e),
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          'Online Lobby',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _LobbyButton(
                  label: 'Create Game',
                  color: const Color(0xFF0f3460),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const CreateGameScreen()),
                  ),
                ),
                const SizedBox(height: 16),
                _LobbyButton(
                  label: 'Join Game',
                  color: const Color(0xFFe94560),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const JoinGameScreen()),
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

class _LobbyButton extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _LobbyButton({
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        child: Text(
          label,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}


