import 'package:speech_to_text/speech_to_text.dart';

class SpeechService {
  SpeechService() : _speech = SpeechToText();

  final SpeechToText _speech;
  bool _isInitialized = false;

  bool get isListening => _speech.isListening;
  bool get isAvailable => _isInitialized;

  Future<bool> initialize() async {
    _isInitialized = await _speech.initialize(
      onError: (error) {},
      onStatus: (status) {},
    );
    return _isInitialized;
  }

  Future<void> startListening({
    required void Function(String text) onResult,
    String localeId = 'en_IN',
  }) async {
    if (!_isInitialized) await initialize();
    await _speech.listen(
      onResult: (result) => onResult(result.recognizedWords),
      localeId: localeId,
      listenMode: ListenMode.confirmation,
      cancelOnError: true,
      partialResults: true,
    );
  }

  Future<void> stopListening() async {
    await _speech.stop();
  }

  Future<List<LocaleName>> getLocales() => _speech.locales();

  String localeForLanguage(String langCode) {
    return switch (langCode) {
      'hi' => 'hi_IN',
      'gu' => 'gu_IN',
      _ => 'en_IN',
    };
  }
}
