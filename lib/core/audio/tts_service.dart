import 'package:flutter_tts/flutter_tts.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../logging/app_logger.dart';

abstract class TtsServiceBase {
  Future<void> speak(String text);
  Future<void> speakSequence(List<String> lines, {Duration pause});
  Future<void> stop();
  bool get isSpeaking;
}

class TtsService implements TtsServiceBase {
  static const String _tag = 'TTS';

  final FlutterTts _tts = FlutterTts();
  bool _speaking = false;
  bool _stopRequested = false;

  @override
  bool get isSpeaking => _speaking;

  Future<void> init() async {
    await _tts.setLanguage('en-US');
    await _tts.setSpeechRate(0.45);
    await _tts.setPitch(1.1);
    await _tts.setVolume(1.0);

    _tts.setCompletionHandler(() {
      _speaking = false;
      AppLogger.debug(_tag, 'Speech completed');
    });

    _tts.setErrorHandler((msg) {
      _speaking = false;
      AppLogger.error(_tag, 'TTS error: $msg');
    });

    AppLogger.info(_tag, 'TTS initialized');
  }

  @override
  Future<void> speak(String text) async {
    await stop();
    _speaking = true;
    _stopRequested = false;
    AppLogger.info(_tag, 'Speaking: "$text"');
    await _tts.speak(text);
  }

  @override
  Future<void> speakSequence(List<String> lines,
      {Duration pause = const Duration(milliseconds: 600)}) async {
    await stop();
    _stopRequested = false;

    for (int i = 0; i < lines.length; i++) {
      if (_stopRequested) break;
      _speaking = true;
      AppLogger.info(_tag, 'Speaking line ${i + 1}/${lines.length}: "${lines[i]}"');
      await _tts.speak(lines[i]);
      await _tts.awaitSpeakCompletion(true);
      if (i < lines.length - 1 && !_stopRequested) {
        await Future.delayed(pause);
      }
    }
    _speaking = false;
  }

  @override
  Future<void> stop() async {
    if (_speaking) {
      _stopRequested = true;
      await _tts.stop();
      _speaking = false;
      AppLogger.debug(_tag, 'Speech stopped');
    }
  }
}

final ttsServiceProvider = Provider<TtsService>((ref) {
  final service = TtsService();
  service.init();
  return service;
});
