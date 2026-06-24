import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:confetti/confetti.dart';
import '../providers/app_provider.dart';
import '../widgets/buddy_widget.dart';
import '../widgets/story_card.dart';
import '../widgets/quiz_card.dart';
import '../widgets/loading_widget.dart';
import '../utils/constants.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 3));
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);

    // Trigger confetti explosion on quiz success
    if (provider.state == AppState.success) {
      _confettiController.play();
    }

    return Scaffold(
      body: Stack(
        alignment: Alignment.center,
        children: [
          // 1. Pastel Background Gradient with Floating Clouds
          Container(
            decoration: const BoxDecoration(
              gradient: AppConstants.bgGradient,
            ),
          ),
          
          // Background Cartoon Clouds
          Positioned(
            top: -40,
            left: -50,
            child: _buildCloud(160, 100),
          ),
          Positioned(
            top: 100,
            right: -60,
            child: _buildCloud(140, 80),
          ),
          Positioned(
            bottom: 80,
            left: -40,
            child: _buildCloud(120, 80),
          ),

          // 2. Scrollable Body Contents
          SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.only(bottom: 40.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 12),
                  
                  // Custom Title Header bar
                  _buildHeader(),
                  const SizedBox(height: 24),

                  // Interactive AI Buddy (Pip the Robot)
                  const BuddyWidget(),
                  const SizedBox(height: 16),

                  // Narrative Story Card
                  const StoryCard(),
                  const SizedBox(height: 16),

                  // Dynamic Section with smooth slide and fade transitions
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 500),
                      transitionBuilder: (Widget child, Animation<double> animation) {
                        return FadeTransition(
                          opacity: animation,
                          child: SlideTransition(
                            position: Tween<Offset>(
                              begin: const Offset(0.0, 0.3),
                              end: Offset.zero,
                            ).animate(CurvedAnimation(
                              parent: animation, 
                              curve: Curves.easeOutBack,
                            )),
                            child: child,
                          ),
                        );
                      },
                      child: _buildDynamicSection(provider),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 3. Floating Confetti Cannon Overlay
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              shouldLoop: false,
              colors: const [
                AppConstants.primaryColor,
                AppConstants.secondaryColor,
                AppConstants.accentColor,
                Colors.pinkAccent,
                Colors.lightBlueAccent,
              ],
              minimumSize: const Size(8, 8),
              maximumSize: const Size(18, 18),
              numberOfParticles: 25,
              gravity: 0.15,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCloud(double width, double height) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.45),
        borderRadius: BorderRadius.circular(100.0),
        boxShadow: [
          BoxShadow(
            color: Colors.white.withOpacity(0.25),
            blurRadius: 16.0,
            spreadRadius: 8,
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.65),
        borderRadius: BorderRadius.circular(30.0),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.face, color: AppConstants.skyBlue, size: 24),
          SizedBox(width: 8),
          Text(
            "Peblo Story Buddy",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppConstants.darkText,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDynamicSection(AppProvider provider) {
    final state = provider.state;

    switch (state) {
      case AppState.loading:
        return const KeyedSubtree(
          key: ValueKey('loading'),
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 24.0),
            child: LoadingWidget(),
          ),
        );
        
      case AppState.error:
        return KeyedSubtree(
          key: const ValueKey('error'),
          child: _buildErrorCard(provider),
        );
        
      case AppState.quizVisible:
      case AppState.success:
        return const KeyedSubtree(
          key: ValueKey('quiz'),
          child: QuizCard(),
        );

      case AppState.playing:
        return KeyedSubtree(
          key: const ValueKey('playing'),
          child: Container(
            padding: const EdgeInsets.all(20.0),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.85),
              borderRadius: BorderRadius.circular(24.0),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.hearing, color: AppConstants.primaryColor),
                SizedBox(width: 8),
                Text(
                  "Listening to the story...",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppConstants.darkText,
                  ),
                ),
              ],
            ),
          ),
        );

      case AppState.idle:
      default:
        return KeyedSubtree(
          key: const ValueKey('idle'),
          child: Container(
            padding: const EdgeInsets.all(20.0),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.75),
              borderRadius: BorderRadius.circular(24.0),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.arrow_upward, color: AppConstants.primaryColor.withOpacity(0.8)),
                const SizedBox(width: 8),
                const Text(
                  "Tap the button to read Pip's story!",
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppConstants.darkText,
                  ),
                ),
              ],
            ),
          ),
        );
    }
  }

  Widget _buildErrorCard(AppProvider provider) {
    return Container(
      padding: const EdgeInsets.all(24.0),
      decoration: BoxDecoration(
        color: AppConstants.cardBg,
        borderRadius: BorderRadius.circular(28.0),
        border: Border.all(color: AppConstants.errorColor.withOpacity(0.4), width: 2),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.error_outline,
            color: AppConstants.errorColor,
            size: 48,
          ),
          const SizedBox(height: 12),
          Text(
            provider.errorMessage ?? "An unexpected voice engine error occurred.",
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppConstants.darkText,
            ),
          ),
          const SizedBox(height: 18),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppConstants.errorColor,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18.0),
              ),
            ),
            onPressed: () => provider.readStory(),
            icon: const Icon(Icons.refresh),
            label: const Text(
              "Retry",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}
