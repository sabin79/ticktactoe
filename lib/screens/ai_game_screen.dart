import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../providers/ai_game_provider.dart';

class AIGameScreen extends StatelessWidget {
  const AIGameScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AIGameProvider(),
      child: const _AIGameView(),
    );
  }
}

class _AIGameView extends StatelessWidget {
  const _AIGameView();

  @override
  Widget build(BuildContext context) {
    final showSelector = context.select((AIGameProvider p) => p.showDifficultySelector);
    final toastTrigger = context.select((AIGameProvider p) => p.toastCounter);

    if (toastTrigger > 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final provider = context.read<AIGameProvider>();
        final message = provider.toastMessage;
        if (message != null) {
          final type = provider.toastType;
          Color bgColor = Colors.grey;
          IconData icon = Icons.handshake;
          switch (type) {
            case AIGameToastType.player:
              bgColor = Colors.blue;
              icon = Icons.emoji_events;
              break;
            case AIGameToastType.ai:
              bgColor = Colors.red;
              icon = Icons.smart_toy;
              break;
            case AIGameToastType.draw:
              bgColor = Colors.grey;
              icon = Icons.handshake;
              break;
          }
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, color: Colors.white),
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
              backgroundColor: bgColor,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              margin: const EdgeInsets.all(24),
              duration: const Duration(seconds: 3),
            ),
          );
          provider.clearToast();
        }
      });
    }

    if (showSelector) {
      return const _DifficultySelector();
    }

    return const _AIGameScaffold();
  }
}

class _AIGameScaffold extends StatelessWidget {
  const _AIGameScaffold();

  @override
  Widget build(BuildContext context) {
    final difficulty = context.select((AIGameProvider p) => p.difficulty);

    return Scaffold(
      backgroundColor: const Color(0xFF1a1a2e),
      appBar: AppBar(
        title: Text(
          'You vs AI ($difficulty)',
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF16213e),
        iconTheme: const IconThemeData(color: Colors.white),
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
                        children: const [
                          Expanded(flex: 5, child: _BoardSection()),
                          SizedBox(width: 24),
                          Expanded(flex: 4, child: _SidePanel()),
                        ],
                      )
                    : const Column(
                        children: [
                          _ScoreBoard(),
                          SizedBox(height: 16),
                          _PlayerIndicator(),
                          SizedBox(height: 16),
                          Expanded(child: _BoardSection()),
                          SizedBox(height: 16),
                          _BottomActions(),
                        ],
                      ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _SidePanel extends StatelessWidget {
  const _SidePanel();

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        _ScoreBoard(),
        SizedBox(height: 16),
        _PlayerIndicator(),
        SizedBox(height: 24),
        _BottomActions(),
      ],
    );
  }
}

class _DifficultySelector extends StatelessWidget {
  const _DifficultySelector();

  @override
  Widget build(BuildContext context) {
    final provider = context.read<AIGameProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFF1a1a2e),
      appBar: AppBar(
        title: const Text(
          'Select Difficulty',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF16213e),
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _DifficultyButton(
                  label: 'Easy',
                  description: '70% random moves',
                  color: Colors.green,
                  onTap: () => provider.selectDifficulty('Easy'),
                ),
                const SizedBox(height: 16),
                _DifficultyButton(
                  label: 'Medium',
                  description: 'Balanced gameplay',
                  color: Colors.blue,
                  onTap: () => provider.selectDifficulty('Medium'),
                ),
                const SizedBox(height: 16),
                _DifficultyButton(
                  label: 'Hard',
                  description: 'Smart AI with depth limit',
                  color: Colors.orange,
                  onTap: () => provider.selectDifficulty('Hard'),
                ),
                const SizedBox(height: 16),
                _DifficultyButton(
                  label: 'Impossible',
                  description: 'Perfect play - unbeatable',
                  color: Colors.red,
                  onTap: () => provider.selectDifficulty('Impossible'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ScoreBoard extends StatelessWidget {
  const _ScoreBoard();

  @override
  Widget build(BuildContext context) {
    final playerScore = context.select((AIGameProvider p) => p.playerScore);
    final aiScore = context.select((AIGameProvider p) => p.aiScore);
    final draws = context.select((AIGameProvider p) => p.draws);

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
          _ScoreTile(label: 'You', score: playerScore, color: Colors.blue),
          _ScoreTile(label: 'Draws', score: draws, color: Colors.grey),
          _ScoreTile(label: 'AI', score: aiScore, color: Colors.red),
        ],
      ),
    ).animate().fadeIn(duration: 300.ms);
  }
}

class _ScoreTile extends StatelessWidget {
  final String label;
  final int score;
  final Color color;

  const _ScoreTile({required this.label, required this.score, required this.color});

  @override
  Widget build(BuildContext context) {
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
}

class _PlayerIndicator extends StatelessWidget {
  const _PlayerIndicator();

  @override
  Widget build(BuildContext context) {
    final aiThinking = context.select((AIGameProvider p) => p.aiThinking);
    final isPlayerTurn = context.select((AIGameProvider p) => p.isPlayerTurn);
    final gameOver = context.select((AIGameProvider p) => p.gameOver);
    final winner = context.select((AIGameProvider p) => p.winner);

    if (aiThinking) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
        decoration: BoxDecoration(
          color: Colors.red.withOpacity(0.15),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.red, width: 2),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: const [
            SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.red),
            ),
            SizedBox(width: 12),
            Text(
              'Bot is thinking...',
              style: TextStyle(
                color: Colors.red,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ).animate().fadeIn(duration: 250.ms);
    }

    final Color activeColor = isPlayerTurn ? Colors.blue : Colors.red;
    String label;
    if (gameOver) {
      if (winner.isEmpty) {
        label = "It's a Draw!";
      } else {
        label = winner == 'X' ? 'You Win! 🎉' : 'AI Wins! 🤖';
      }
    } else {
      label = isPlayerTurn ? "Your Turn" : "AI's Turn";
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
      decoration: BoxDecoration(
        color: activeColor.withOpacity(0.15),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: activeColor, width: 2),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: activeColor,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
    ).animate().fadeIn(duration: 250.ms);
  }
}

class _BoardSection extends StatelessWidget {
  const _BoardSection();

  @override
  Widget build(BuildContext context) {
    return Card(
      color: const Color(0xFF16213e),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 6,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Center(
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
                  itemBuilder: (context, index) => _BoardCell(index: index),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _BoardCell extends StatelessWidget {
  final int index;

  const _BoardCell({required this.index});

  @override
  Widget build(BuildContext context) {
    final value = context.select((AIGameProvider p) => p.board[index]);
    final canTap = context.select((AIGameProvider p) => p.canTapCell(index));
    final isX = value == 'X';

    return GestureDetector(
      onTap: canTap ? () => context.read<AIGameProvider>().makePlayerMove(index) : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutBack,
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
          )
              .animate(target: value.isEmpty ? 0 : 1)
              .scale(delay: 50.ms, duration: 200.ms, curve: Curves.elasticOut)
              .fadeIn(duration: 150.ms),
        ),
      )
          .animate()
          .scale(delay: (index * 30).ms, duration: 300.ms, curve: Curves.easeOut)
          .fadeIn(delay: (index * 30).ms),
    );
  }
}

class _BottomActions extends StatelessWidget {
  const _BottomActions();

  @override
  Widget build(BuildContext context) {
    final gameOver = context.select((AIGameProvider p) => p.gameOver);
    final provider = context.read<AIGameProvider>();

    return Column(
      children: [
        if (gameOver)
          ElevatedButton.icon(
            onPressed: provider.resetGame,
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
              .scale(delay: 100.ms, duration: 300.ms, curve: Curves.easeOutBack),
        if (gameOver) const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            ElevatedButton.icon(
              onPressed: provider.resetGame,
              icon: const Icon(Icons.refresh),
              label: const Text('New Game'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0f3460),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            )
                .animate()
                .fadeIn(duration: 300.ms)
                .slideX(begin: -0.2),
            const SizedBox(width: 10),
            ElevatedButton.icon(
              onPressed: provider.openDifficultySelector,
              icon: const Icon(Icons.settings),
              label: const Text('Change Difficulty'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF16c79a),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            )
                .animate()
                .fadeIn(duration: 300.ms)
                .slideX(begin: 0.2),
          ],
        ),
        const SizedBox(height: 12),
        ElevatedButton.icon(
          onPressed: provider.resetScores,
          icon: const Icon(Icons.delete_outline),
          label: const Text('Reset Score'),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFe94560),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        )
            .animate()
            .fadeIn(duration: 300.ms),
      ],
    );
  }
}

class _DifficultyButton extends StatelessWidget {
  final String label;
  final String description;
  final Color color;
  final VoidCallback onTap;

  const _DifficultyButton({
    required this.label,
    required this.description,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 70,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              label,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            Text(
              description,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.normal),
            ),
          ],
        ),
      ),
    );
  }
}

