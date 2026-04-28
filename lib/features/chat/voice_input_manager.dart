import 'package:speech_to_text/speech_to_text.dart';

class VoiceInputManager {
  VoiceInputManager() : _speechToText = SpeechToText();

  final SpeechToText _speechToText;

  bool _speechReady = false;
  bool _isListening = false;

  bool get speechReady => _speechReady;
  bool get isListening => _isListening;

  Future<void> initialize({required void Function() onStateChanged}) async {
    final ready = await _speechToText.initialize(
      onStatus: (status) {
        if (status == 'done' || status == 'notListening') {
          _isListening = false;
          onStateChanged();
        }
      },
      onError: (_) {
        _isListening = false;
        onStateChanged();
      },
    );

    _speechReady = ready;
    onStateChanged();
  }

  Future<void> toggle({
    required void Function() onStateChanged,
    required void Function(String recognizedWords, bool finalResult) onResult,
  }) async {
    if (!_speechReady) {
      await initialize(onStateChanged: onStateChanged);
      if (!_speechReady) return;
    }

    if (_isListening) {
      await _speechToText.stop();
      _isListening = false;
      onStateChanged();
      return;
    }

    _isListening = true;
    onStateChanged();

    await _speechToText.listen(
      onResult: (result) {
        onResult(result.recognizedWords, result.finalResult);
        if (result.finalResult) {
          _isListening = false;
          onStateChanged();
        }
      },
      listenFor: const Duration(seconds: 30),
      pauseFor: const Duration(seconds: 3),
      localeId: 'en_US',
    );
  }

  Future<void> stop({required void Function() onStateChanged}) async {
    await _speechToText.stop();
    _isListening = false;
    onStateChanged();
  }
}