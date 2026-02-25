import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'offline_game_screen.dart';
import 'online_lobby_screen.dart';
import 'ai_game_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  RewardedAd? _rewardedAd;
  bool _isAdLoading = false;

  @override
  void initState() {
    super.initState();
    loadAds();
  }

  @override
  void dispose() {
    _rewardedAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1a1a2e),
      appBar: AppBar(
        title: const Text(
          'Tic Tac Toe',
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
                _MenuButton(
                  label: 'Play Offline',
                  color: const Color(0xFF0f3460),
                  icon: Icons.videogame_asset,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const OfflineGameScreen(),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 16),
                _MenuButton(
                  label: 'Play with Bot',
                  color: const Color(0xFF16c79a),
                  icon: Icons.smart_toy,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const AIGameScreen(),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 16),
                _MenuButton(
                  label: 'Play Online',
                  color: const Color(0xFFe94560),
                  icon: Icons.public,
                  onTap: () {
                    showAds(() {
                      // Navigate only after ad is dismissed or failed
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) {
                            return const OnlineLobbyScreen();
                          },
                        ),
                      );
                    });
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void loadAds() {
    if (_isAdLoading) return;

    _isAdLoading = true;

    RewardedAd.load(
      adUnitId: 'ca-app-pub-3940256099942544~3347511713', // Replace with your actual ad unit ID
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          debugPrint("Rewarded ad loaded successfully");
        setState(() {
            _rewardedAd = ad;
        });
          _isAdLoading = false;
        },
        onAdFailedToLoad: (error) {
          debugPrint("Failed to load rewarded ad: $error");
          _rewardedAd = null;
          _isAdLoading = false;
        },
      ),
    );
  }

  void showAds(VoidCallback onAdComplete) {
    if (_rewardedAd != null) {
      _rewardedAd!.fullScreenContentCallback = FullScreenContentCallback(
        onAdShowedFullScreenContent: (ad) {
          debugPrint("Ad showed full screen content");
        },
        onAdDismissedFullScreenContent: (ad) {
          debugPrint("Ad dismissed");
          ad.dispose();
          _rewardedAd = null;
          
          // Load next ad for future use
          loadAds();
          
          // Navigate after ad is dismissed
          onAdComplete();
        },
        onAdFailedToShowFullScreenContent: (ad, error) {
          debugPrint("Ad failed to show: $error");
          ad.dispose();
          _rewardedAd = null;
          
          // Load next ad for future use
          loadAds();
          
          // Navigate even if ad fails to show
          onAdComplete();
        },
      );

      _rewardedAd!.show(
        onUserEarnedReward: (ad, reward) {
          debugPrint("User earned reward: ${reward.amount} ${reward.type}");
        },
      );
    } else {
      // If no ad is loaded, navigate immediately
      debugPrint("No ad loaded, navigating directly");
      onAdComplete();
      
      // Try to load ad for next time
      loadAds();
    }
  }
}

class _MenuButton extends StatelessWidget {
  final String label;
  final Color color;
  final IconData icon;
  final VoidCallback onTap;

  const _MenuButton({
    required this.label,
    required this.color,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton.icon(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 2,
        ),
        icon: Icon(icon, size: 24),
        label: Text(
          label,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}