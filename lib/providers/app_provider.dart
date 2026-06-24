import 'package:flutter/material.dart';
import '../models/quiz_model.dart';
import '../services/tts_service.dart';
import '../utils/constants.dart';

enum AppState {
  idle,
  loading,
  playing,
  quizVisible,
  success,
  error
}

enum BuddyMood {
  idle,
  reading,
  happy,
  sad
}

class AppProvider with ChangeNotifier {
  final TtsService _ttsService = TtsService();

  AppState _state = AppState.idle;
  BuddyMood _buddyMood = BuddyMood.idle;

  QuizModel? _quiz;
  String? _errorMessage;
  String? _selectedAnswer;

  // Counter to trigger the shake animation in the UI when wrong answer is selected
  int _shakeTrigger = 0;

  AppState get state => _state;
  BuddyMood get buddyMood => _buddyMood;
  QuizModel? get quiz => _quiz;
  String? get errorMessage => _errorMessage;
  String? get selectedAnswer => _selectedAnswer;
  int get shakeTrigger => _shakeTrigger;

  AppProvider() {
    _loadQuiz();
    _setupTtsCallbacks();
  }

  void _loadQuiz() {
    try {
      _quiz = QuizModel.fromJsonString(AppConstants.rawQuizJson);
    } catch (e) {
      _errorMessage = "Oops! We couldn't load the quiz questions.";
      _state = AppState.error;
    }
  }

  void _setupTtsCallbacks() {
    _ttsService.onStart = () {
      _state = AppState.playing;
      _buddyMood = BuddyMood.reading;
      _errorMessage = null;
      notifyListeners();
    };

    _ttsService.onComplete = () {
      _state = AppState.quizVisible;
      _buddyMood = BuddyMood.idle;
      notifyListeners();
    };

    _ttsService.onPause = () {
      _state = AppState.idle;
      _buddyMood = BuddyMood.idle;
      notifyListeners();
    };

    _ttsService.onError = (message) {
      _state = AppState.error;
      _buddyMood = BuddyMood.sad;
      _errorMessage = message;
      notifyListeners();
    };
  }

  /// Triggers reading the story. Simulates minor delay for network/engine prep
  Future<void> readStory() async {
    _state = AppState.loading;
    _errorMessage = null;
    notifyListeners();

    // Standard kid-friendly feedback delay
    await Future.delayed(const Duration(milliseconds: 600));

    await _ttsService.speak(AppConstants.storyText);
  }

  /// Pauses speaking
  Future<void> pauseStory() async {
    await _ttsService.pause();
  }

  /// Stops TTS and resets to idle
  Future<void> stopStory() async {
    await _ttsService.stop();
    _state = AppState.idle;
    _buddyMood = BuddyMood.idle;
    notifyListeners();
  }

  /// Submits the selected answer for evaluation
  void submitAnswer(String option) {
    if (_quiz == null) return;

    _selectedAnswer = option;
    if (option == _quiz!.answer) {
      _state = AppState.success;
      _buddyMood = BuddyMood.happy;
    } else {
      // Wrong answer: keep in quizVisible, set buddy to sad, trigger shake
      _buddyMood = BuddyMood.sad;
      _shakeTrigger++;
    }
    notifyListeners();
  }

  /// Resets quiz to allow retry or selection
  void resetQuiz() {
    _selectedAnswer = null;
    _state = AppState.quizVisible;
    _buddyMood = BuddyMood.idle;
    notifyListeners();
  }

  /// Resets the whole game loop back to start
  void resetApp() {
    _selectedAnswer = null;
    _state = AppState.idle;
    _buddyMood = BuddyMood.idle;
    _errorMessage = null;
    _ttsService.stop();
    notifyListeners();
  }

  @override
  void dispose() {
    _ttsService.dispose();
    super.dispose();
  }
}
