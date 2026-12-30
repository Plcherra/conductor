import "package:flutter/foundation.dart";
import "package:flutter_tts/flutter_tts.dart";

/// Spoken playback for call rehearsal. Failures stay silent so tests and
/// missing platform voices do not crash the practice screen.
class SpeechPlayer {
  SpeechPlayer({FlutterTts? tts}) : _tts = tts ?? FlutterTts();

  final FlutterTts _tts;
  bool _ready = false;

  Future<void> speak(String text, {String language = "en"}) async {
    final line = text.trim();
    if (line.isEmpty) return;
    try {
      if (!_ready) {
        await _tts.setSpeechRate(0.42);
        await _tts.setVolume(1);
        await _tts.setPitch(1);
        _ready = true;
      }
      await _tts.stop();
      await _tts.setLanguage(_locale(language));
      await _tts.speak(line);
    } catch (error, stack) {
      debugPrint("speech playback unavailable: $error\n$stack");
    }
  }

  Future<void> stop() async {
    try {
      await _tts.stop();
    } catch (_) {}
  }

  String _locale(String language) {
    switch (language) {
      case "pt":
        return "pt-BR";
      case "es":
        return "es-US";
      default:
        return "en-US";
    }
  }
}
