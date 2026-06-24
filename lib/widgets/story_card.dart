import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../utils/constants.dart';

class StoryCard extends StatelessWidget {
  const StoryCard({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    final state = provider.state;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
      decoration: BoxDecoration(
        color: AppConstants.cardBg,
        borderRadius: BorderRadius.circular(32.0),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F3E8B).withOpacity(0.08),
            blurRadius: 24.0,
            offset: const Offset(0, 12),
          ),
        ],
        border: Border.all(
          color: state == AppState.playing 
              ? AppConstants.primaryColor.withOpacity(0.4) 
              : Colors.transparent,
          width: 3,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            // Decorative Header/Title
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.auto_stories,
                  color: AppConstants.primaryColor,
                  size: 28,
                ),
                const SizedBox(width: 8),
                Text(
                  "Pip's Big Adventure",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppConstants.darkText.withOpacity(0.9),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Story Text
            Text(
              AppConstants.storyText,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 18,
                height: 1.6,
                fontWeight: FontWeight.w500,
                color: AppConstants.darkText,
              ),
            ),
            const SizedBox(height: 24),

            // Large action button for kids
            _buildActionButton(context, provider),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton(BuildContext context, AppProvider provider) {
    final state = provider.state;

    if (state == AppState.loading) {
      return Container(
        height: 60,
        decoration: BoxDecoration(
          color: AppConstants.accentColor,
          borderRadius: BorderRadius.circular(22.0),
        ),
        child: const Center(
          child: SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(
              strokeWidth: 3.5,
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          ),
        ),
      );
    }

    if (state == AppState.playing) {
      return Row(
        children: [
          // Pause control
          Expanded(
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppConstants.skyBlue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16.0),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20.0),
                ),
                elevation: 4,
              ),
              onPressed: () => provider.pauseStory(),
              icon: const Icon(Icons.pause, size: 24),
              label: const Text(
                "Pause",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          const SizedBox(width: 12),
          // Stop control
          Expanded(
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppConstants.errorColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16.0),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20.0),
                ),
                elevation: 4,
              ),
              onPressed: () => provider.stopStory(),
              icon: const Icon(Icons.stop, size: 24),
              label: const Text(
                "Stop",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      );
    }

    // Default state: click to start voice narration
    return SizedBox(
      width: double.infinity,
      height: 62,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppConstants.primaryColor,
          foregroundColor: Colors.white,
          shadowColor: AppConstants.primaryColor.withOpacity(0.4),
          elevation: 6,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22.0),
          ),
        ),
        onPressed: () => provider.readStory(),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.volume_up, size: 28),
            SizedBox(width: 10),
            Text(
              "Read Me a Story!",
              style: TextStyle(
                fontSize: 20, 
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
