import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:speech_to_text/speech_to_text.dart';

final sttServiceProvider = Provider<SttService>((ref) => DeviceSttService());

class SttService {
  Future<bool> start({
    required String language,
    required void Function(String partial, double amplitude) onPartial,
    required void Function(String transcript) onFinal,
  }) async =>
      false;

  Future<void> stop() async {}

  Future<void> cancel() async {}
}

class DeviceSttService extends SttService {
  final SpeechToText _speech = SpeechToText();
  var _ready = false;

  @override
  Future<bool> start({
    required String language,
    required void Function(String partial, double amplitude) onPartial,
    required void Function(String transcript) onFinal,
  }) async {
    if (Platform.environment['FLUTTER_TEST'] == 'true') return false;
    try {
      _ready = _ready || await _speech.initialize();
      if (!_ready) return false;
      await _speech.listen(
        onResult: (result) {
          if (result.finalResult) {
            onFinal(result.recognizedWords);
          } else {
            onPartial(result.recognizedWords, 0.4);
          }
        },
        listenOptions: SpeechListenOptions(
          listenFor: const Duration(seconds: 60),
          pauseFor: const Duration(milliseconds: 2500),
          localeId: _locale(language),
          partialResults: true,
        ),
        onSoundLevelChange: (level) {
          final amp = ((level + 45) / 45).clamp(0.05, 1.0);
          onPartial(_speech.lastRecognizedWords, amp);
        },
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> stop() async {
    try {
      await _speech.stop();
    } catch (_) {}
  }

  @override
  Future<void> cancel() async {
    try {
      await _speech.cancel();
    } catch (_) {}
  }

  String _locale(String language) => switch (language) {
        'ta' => 'ta_IN',
        'bn' => 'bn_IN',
        'mr' => 'mr_IN',
        'te' => 'te_IN',
        'en' => 'en_IN',
        _ => 'hi_IN',
      };
}
