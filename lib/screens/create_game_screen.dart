import 'package:flutter/material.dart';
import '../services/firebase_service.dart';
import 'online_game_screen.dart';

class CreateGameScreen extends StatefulWidget {
  const CreateGameScreen({super.key});

  @override
  State<CreateGameScreen> createState() => _CreateGameScreenState();
}

class _CreateGameScreenState extends State<CreateGameScreen> {
  String? code;
  bool loading = false;
  late final String userId;
  String? error;
  final TextEditingController _nameCtrl = TextEditingController();
  bool _created = false;

  @override
  void initState() {
    super.initState();
    userId = DateTime.now().microsecondsSinceEpoch.toString();
  }

  Future<void> _create() async {
    try {
      final name = _nameCtrl.text.trim();
      if (name.isEmpty) return;
      setState(() {
        loading = true;
        error = null;
      });
      await FirebaseService.instance.init();
      final c = await FirebaseService.instance.createGame(userId, name);
      setState(() {
        code = c;
        loading = false;
        _created = true;
      });
      FirebaseService.instance.gameStream(c).listen((event) {
        final map = (event.snapshot.value as Map?) ?? {};
        if (map['status'] == 'playing') {
          if (!mounted) return;
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (_) => OnlineGameScreen(
                gameCode: c,
                userId: userId,
                isX: true,
                playerName: name,
              ),
            ),
          );
        }
      });
    } catch (e) {
      setState(() {
        loading = false;
        error = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1a1a2e),
      appBar: AppBar(
        backgroundColor: const Color(0xFF16213e),
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text('Create Game', style: TextStyle(color: Colors.white)),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (!_created) ...[
                TextField(
                  controller: _nameCtrl,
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
                SizedBox(
                  height: 52,
                  child: ElevatedButton(
                    onPressed: loading ? null : _create,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0f3460),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: loading
                        ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                        : const Text('Create Game'),
                  ),
                ),
                if (error != null) ...[
                  const SizedBox(height: 12),
                  Text(error!, style: const TextStyle(color: Colors.redAccent)),
                ],
              ] else if (loading) ...[
                const CircularProgressIndicator(color: Colors.white),
                const SizedBox(height: 16),
                const Text('Creating game...', style: TextStyle(color: Colors.white)),
              ] else if (error != null) ...[
                const Icon(Icons.error_outline, color: Colors.redAccent, size: 40),
                const SizedBox(height: 12),
                Text(
                  error!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.redAccent),
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      loading = true;
                      error = null;
                    });
                    _create();
                  },
                  child: const Text('Retry'),
                ),
              ] else ...[
                const Text(
                  'Share this code',
                  style: TextStyle(color: Colors.white70, fontSize: 16),
                ),
                const SizedBox(height: 8),
                Text(
                  code ?? '',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 40,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 4,
                  ),
                ),
                const SizedBox(height: 16),
                const Text('Waiting for opponent...', style: TextStyle(color: Colors.white70)),
                const SizedBox(height: 16),
                const SizedBox(
                  height: 28,
                  width: 28,
                  child: CircularProgressIndicator(strokeWidth: 3, color: Colors.white),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}


