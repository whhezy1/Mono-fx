import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

class TtsService {
  TtsService._();
  static final instance = TtsService._();

  final _tts = FlutterTts();
  var _ready = false;

  Future<void> init() async {
    if (_ready || kIsWeb) return;
    try {
      await _tts.setSpeechRate(0.45);
      await _tts.setPitch(1.0);
      _ready = true;
    } catch (_) {}
  }

  Future<void> speak(String text) async {
    if (!_ready) await init();
    if (!_ready) return;
    try {
      await _tts.stop();
      await _tts.speak(text);
    } catch (_) {}
  }

  Future<void> stop() async {
    try { await _tts.stop(); } catch (_) {}
  }
}
