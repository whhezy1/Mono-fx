import 'package:flutter/foundation.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

class SpeechInputService {
  SpeechInputService._();
  static final instance = SpeechInputService._();

  final _speech = stt.SpeechToText();
  var _ready = false;

  Future<bool> ensureReady() async {
    if (kIsWeb) return false;
    if (_ready) return true;
    try {
      _ready = await _speech.initialize();
    } catch (_) {
      _ready = false;
    }
    return _ready;
  }

  Future<void> listen({required void Function(String text) onResult}) async {
    final ok = await ensureReady();
    if (!ok) return;
    try {
      await _speech.listen(
        onResult: (r) {
          final t = r.recognizedWords.trim();
          if (t.isNotEmpty) onResult(t);
        },
        listenOptions: stt.SpeechListenOptions(
          listenMode: stt.ListenMode.dictation,
          cancelOnError: true,
          partialResults: true,
          autoPunctuation: false,
          listenFor: const Duration(seconds: 8),
          pauseFor: const Duration(seconds: 2),
        ),
      );
    } catch (_) {}
  }

  Future<void> stop() async {
    try { await _speech.stop(); } catch (_) {}
  }

  bool get isListening => _speech.isListening;
}
