import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

class TtsService {
  final FlutterTts _flutterTts = FlutterTts();

  // Callbacks for notifying state changes to the listener
  VoidCallback? onStart;
  VoidCallback? onComplete;
  VoidCallback? onPause;
  Function(String message)? onError;

  TtsService() {
    _initTts();
  }

  void _initTts() {
    _flutterTts.setStartHandler(() {
      if (onStart != null) onStart!();
    });

    _flutterTts.setCompletionHandler(() {
      if (onComplete != null) onComplete!();
    });

    _flutterTts.setCancelHandler(() {
      if (onComplete != null) onComplete!();
    });

    _flutterTts.setPauseHandler(() {
      if (onPause != null) onPause!();
    });

    _flutterTts.setErrorHandler((dynamic msg) {
      if (onError != null) onError!(msg.toString());
    });
  }

  /// Speaks the provided text with child-friendly settings
  Future<void> speak(String text) async {
    try {
      // Set to English US or default fallback
      await _flutterTts.setLanguage("en-US");
      
      // Slower speed so kids can follow along easily
      await _flutterTts.setSpeechRate(0.4); 
      
      // Maximum volume
      await _flutterTts.setVolume(1.0);
      
      // Slightly higher pitch for a cute, robotic buddy voice
      await _flutterTts.setPitch(1.3);

      final dynamic result = await _flutterTts.speak(text);
      if (result is int && result == 0) {
        if (onError != null) onError!("TTS engine failed to start speaking.");
      }
    } catch (e) {
      if (onError != null) onError!("TTS failed: ${e.toString()}");
    }
  }

  /// Pauses the audio playback
  Future<void> pause() async {
    try {
      await _flutterTts.pause();
    } catch (e) {
      if (onError != null) onError!("TTS pause failed: ${e.toString()}");
    }
  }

  /// Stops the audio playback
  Future<void> stop() async {
    try {
      await _flutterTts.stop();
    } catch (e) {
      if (onError != null) onError!("TTS stop failed: ${e.toString()}");
    }
  }

  /// Releases resources
  void dispose() {
    _flutterTts.stop();
  }
}
