import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';

final ttsServiceProvider = Provider<TtsService>((ref) => TtsService());

class TtsService {
  FlutterTts? _tts;

  Future<void> speak(String text, String language, {void Function()? onDone}) async {
    if (text.trim().isEmpty || Platform.environment['FLUTTER_TEST'] == 'true') {
      onDone?.call();
      return;
    }
    try {
      final tts = _tts ??= FlutterTts();
      await tts.setLanguage(_locale(language));
      await tts.setSpeechRate(0.45);
      tts.setCompletionHandler(() => onDone?.call());
      await tts.speak(text);
    } catch (_) {
      onDone?.call();
    }
  }

  Future<void> stop() async {
    try {
      await _tts?.stop();
    } catch (_) {}
  }

  String _locale(String language) => switch (language) {
        'ta' => 'ta-IN',
        'bn' => 'bn-IN',
        'mr' => 'mr-IN',
        'te' => 'te-IN',
        'en' => 'en-IN',
        _ => 'hi-IN',
      };
}
