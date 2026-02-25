import 'package:flutter/material.dart';
import '../services/firebase_service.dart';
import 'online_game_screen.dart';

class JoinGameScreen extends StatefulWidget {
  const JoinGameScreen({super.key});

  @override
  State<JoinGameScreen> createState() => _JoinGameScreenState();
}

class _JoinGameScreenState extends State<JoinGameScreen> {
  final TextEditingController controller = TextEditingController();
  final TextEditingController nameController = TextEditingController();
  bool loading = false;
  String? error;
  late final String userId;

  @override
  void initState() {
    super.initState();
    userId = DateTime.now().microsecondsSinceEpoch.toString();
  }

  Future<void> _join() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      await FirebaseService.instance.init();
      final code = controller.text.trim().toUpperCase();
      final name = nameController.text.trim();
      if (name.isEmpty) {
        throw Exception('Please enter your name');
      }
      await FirebaseService.instance.joinGame(code, userId, name);
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => OnlineGameScreen(
            gameCode: code,
            userId: userId,
            isX: false,
            playerName: name,
          ),
        ),
      );
    } catch (e) {
      setState(() {
        error = e.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1a1a2e),
      appBar: AppBar(
        backgroundColor: const Color(0xFF16213e),
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text('Join Game', style: TextStyle(color: Colors.white)),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    filled: true,
                    fillColor: Color(0xFF16213e),
                    hintText: 'Enter your name',
                    hintStyle: TextStyle(color: Colors.white54),
                    border: OutlineInputBorder(borderSide: BorderSide.none, borderRadius: BorderRadius.all(Radius.circular(12))),
                  ),
                  style: const TextStyle(color: Colors.white),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: controller,
                  textCapitalization: TextCapitalization.characters,
                  maxLength: 6,
                  decoration: const InputDecoration(
                    counterText: '',
                    filled: true,
                    fillColor: Color(0xFF16213e),
                    hintText: 'Enter game code',
                    hintStyle: TextStyle(color: Colors.white54),
                    border: OutlineInputBorder(borderSide: BorderSide.none, borderRadius: BorderRadius.all(Radius.circular(12))),
                  ),
                  style: const TextStyle(color: Colors.white, letterSpacing: 2),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 52,
                  child: ElevatedButton(
                    onPressed: loading ? null : _join,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFe94560),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: loading
                        ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                        : const Text('Join', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
                if (error != null) ...[
                  const SizedBox(height: 12),
                  Text(error!, style: const TextStyle(color: Colors.redAccent)),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}


