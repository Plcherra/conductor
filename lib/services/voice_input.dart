import "package:speech_to_text/speech_to_text.dart";

import "../core/locale_config.dart";

enum VoiceInputFailure { none, denied, unavailable }

class VoiceInputResult {
  const VoiceInputResult({
    required this.started,
    this.failure = VoiceInputFailure.none,
  });

  final bool started;
  final VoiceInputFailure failure;
}

/// Maps the app language to a speech locale. Portuguese uses Brazil.
String speechLocaleFor(String language) {
  switch (LocaleConfig.normalize(language)) {
    case "es":
      return "es_US";
    case "en":
      return "en_US";
    default:
      return "pt_BR";
  }
}

List<String> speechLocaleFallbacks(String language) {
  switch (LocaleConfig.normalize(language)) {
    case "es":
      return const ["es_US", "es_MX", "es_ES", "es"];
    case "en":
      return const ["en_US", "en_GB", "en"];
    default:
      return const ["pt_BR", "pt_PT", "pt"];
  }
}

abstract class VoiceInput {
  bool get isListening;

  Future<VoiceInputResult> start({
    required String language,
    required void Function(String text, bool isFinal) onText,
    void Function()? onDone,
  });

  Future<void> stop();
}

class SpeechVoiceInput implements VoiceInput {
  SpeechVoiceInput({SpeechToText? speech}) : _speech = speech ?? SpeechToText();

  final SpeechToText _speech;
  var _ready = false;

  @override
  bool get isListening => _speech.isListening;

  @override
  Future<VoiceInputResult> start({
    required String language,
    required void Function(String text, bool isFinal) onText,
    void Function()? onDone,
  }) async {
    try {
      if (!_ready) {
        _ready = await _speech.initialize(
          onError: (_) {},
          onStatus: (status) {
            if (status == "done" || status == "notListening") {
              onDone?.call();
            }
          },
        );
      }
      if (!_ready) {
        final allowed = await _speech.hasPermission;
        return VoiceInputResult(
          started: false,
          failure: allowed
              ? VoiceInputFailure.unavailable
              : VoiceInputFailure.denied,
        );
      }

      final localeId = await _resolveLocale(language);
      await _speech.listen(
        listenOptions: SpeechListenOptions(
          localeId: localeId,
          listenMode: ListenMode.confirmation,
          partialResults: true,
          cancelOnError: true,
        ),
        onResult: (result) {
          onText(result.recognizedWords, result.finalResult);
        },
      );
      return const VoiceInputResult(started: true);
    } catch (_) {
      return const VoiceInputResult(
        started: false,
        failure: VoiceInputFailure.unavailable,
      );
    }
  }

  @override
  Future<void> stop() async {
    try {
      await _speech.stop();
    } catch (_) {}
  }

  Future<String> _resolveLocale(String language) async {
    final wanted = speechLocaleFallbacks(language);
    try {
      final available = await _speech.locales();
      final ids = available.map((item) => item.localeId.replaceAll("-", "_"));
      for (final candidate in wanted) {
        for (final id in ids) {
          if (id.toLowerCase() == candidate.toLowerCase()) return id;
        }
      }
      for (final candidate in wanted) {
        final prefix = candidate.split("_").first.toLowerCase();
        for (final id in ids) {
          if (id.toLowerCase().startsWith(prefix)) return id;
        }
      }
    } catch (_) {}
    return speechLocaleFor(language);
  }
}
