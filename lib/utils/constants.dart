import 'package:flutter/material.dart';

class AppConstants {
  // Brand / Theme Colors
  static const Color primaryColor = Color(0xFFFF6B8B); // Bubblegum Pink
  static const Color secondaryColor = Color(0xFF4ECDC4); // Minty Teal
  static const Color accentColor = Color(0xFFFFBE0B); // Sunshine Yellow
  static const Color skyBlue = Color(0xFF3A86C8); // Royal Sky Blue
  static const Color softBlueBg = Color(0xFFE8F1F5); // Soft blue pastel background
  static const Color cardBg = Colors.white;
  static const Color darkText = Color(0xFF2C3E50); // Soft dark slate text
  static const Color lightText = Colors.white;
  static const Color errorColor = Color(0xFFFF4D4D); // Warm error red
  static const Color successColor = Color(0xFF4CAF50); // Playful green

  // Linear Gradients for UI
  static const Gradient bgGradient = LinearGradient(
    colors: [Color(0xFFF3F8FA), Color(0xFFE5EFF2)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const Gradient buddyGradient = LinearGradient(
    colors: [Color(0xFF3D8BFF), Color(0xFF2575FC)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Story Text
  static const String storyText = 
      "Once upon a time, a clever little robot named Pip lost his shiny blue gear in the Whispering Woods...";

  // Raw Quiz JSON (to demonstrate dynamic rendering)
  static const String rawQuizJson = '''
  {
    "question": "What colour was Pip the Robot's lost gear?",
    "options": ["Red", "Green", "Blue", "Yellow"],
    "answer": "Blue"
  }
  ''';
}
