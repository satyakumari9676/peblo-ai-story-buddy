import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../utils/constants.dart';

class ShakeCurve extends Curve {
  const ShakeCurve();

  @override
  double transformInternal(double t) {
    // 4 quick back-and-forth oscillations for child error feedback
    return math.sin(t * 4 * math.pi * 2);
  }
}

class QuizCard extends StatefulWidget {
  const QuizCard({super.key});

  @override
  State<QuizCard> createState() => _QuizCardState();
}

class _QuizCardState extends State<QuizCard> with SingleTickerProviderStateMixin {
  late AnimationController _shakeController;
  late Animation<double> _shakeAnimation;
  int _lastShakeTrigger = 0;

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    _shakeAnimation = Tween<double>(begin: 0.0, end: 10.0).animate(
      CurvedAnimation(
        parent: _shakeController,
        curve: const ShakeCurve(),
      ),
    );
  }

  @override
  void dispose() {
    _shakeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    final quiz = provider.quiz;
    final state = provider.state;

    if (quiz == null) return const SizedBox.shrink();

    // Trigger shake animation and heavy rumble haptic feedback when wrong answer is hit
    if (provider.shakeTrigger > _lastShakeTrigger) {
      _lastShakeTrigger = provider.shakeTrigger;
      _shakeController.forward(from: 0.0);
      HapticFeedback.vibrate(); // Physical shake feedback
    }

    final isSuccess = state == AppState.success;

    return AnimatedBuilder(
      animation: _shakeAnimation,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(_shakeAnimation.value, 0),
          child: child,
        );
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
        decoration: BoxDecoration(
          color: AppConstants.cardBg,
          borderRadius: BorderRadius.circular(32.0),
          boxShadow: [
            BoxShadow(
              color: isSuccess 
                  ? AppConstants.successColor.withOpacity(0.12)
                  : const Color(0xFF0F3E8B).withOpacity(0.08),
              blurRadius: 24.0,
              offset: const Offset(0, 12),
            ),
          ],
          border: Border.all(
            color: isSuccess 
                ? AppConstants.successColor.withOpacity(0.6) 
                : Colors.transparent,
            width: 3,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10.0),
                    decoration: BoxDecoration(
                      color: isSuccess 
                          ? AppConstants.successColor.withOpacity(0.1) 
                          : AppConstants.secondaryColor.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      isSuccess ? Icons.star : Icons.quiz,
                      color: isSuccess ? AppConstants.successColor : AppConstants.secondaryColor,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      isSuccess ? "Perfect! You're a Star!" : "Robot Buddy Quiz!",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: isSuccess ? AppConstants.successColor : AppConstants.darkText,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Question text
              Text(
                quiz.question,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppConstants.darkText,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 20),

              // Dynamically rendered options list
              ...quiz.options.map((option) => _buildOptionButton(context, provider, option)),

              if (isSuccess) ...[
                const SizedBox(height: 16),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppConstants.successColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16.0),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(22.0),
                    ),
                    elevation: 3,
                    shadowColor: AppConstants.successColor.withOpacity(0.4),
                  ),
                  onPressed: () {
                    HapticFeedback.mediumImpact();
                    provider.resetApp();
                  },
                  child: const Text(
                    "Play Again!",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOptionButton(BuildContext context, AppProvider provider, String option) {
    final selectedAnswer = provider.selectedAnswer;
    final isSuccess = provider.state == AppState.success;
    final isThisSelected = selectedAnswer == option;
    final isCorrectOption = option == provider.quiz?.answer;

    Color cardBorderColor = Colors.grey.shade200;
    Color cardBgColor = Colors.white;
    Widget? trailingIcon;

    if (isThisSelected) {
      if (isCorrectOption) {
        cardBorderColor = AppConstants.successColor;
        cardBgColor = AppConstants.successColor.withOpacity(0.1);
        trailingIcon = const Icon(Icons.check_circle, color: AppConstants.successColor, size: 24);
      } else {
        cardBorderColor = AppConstants.errorColor;
        cardBgColor = AppConstants.errorColor.withOpacity(0.1);
        trailingIcon = const Icon(Icons.cancel, color: AppConstants.errorColor, size: 24);
      }
    } else if (isSuccess && isCorrectOption) {
      // Keep correct option highlighted if success state is reached
      cardBorderColor = AppConstants.successColor;
      cardBgColor = AppConstants.successColor.withOpacity(0.05);
      trailingIcon = const Icon(Icons.check_circle, color: AppConstants.successColor, size: 24);
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: InkWell(
        onTap: isSuccess 
            ? null 
            : () {
                HapticFeedback.lightImpact();
                provider.submitAnswer(option);
              },
        borderRadius: BorderRadius.circular(18.0),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
          decoration: BoxDecoration(
            color: cardBgColor,
            borderRadius: BorderRadius.circular(18.0),
            border: Border.all(color: cardBorderColor, width: 2.5),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  option,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppConstants.darkText,
                  ),
                ),
              ),
              if (trailingIcon != null) trailingIcon,
            ],
          ),
        ),
      ),
    );
  }
}
