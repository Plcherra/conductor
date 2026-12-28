/// Placeholders for speech-to-text, text-to-speech, and later Twilio calls.
/// The chat UI already has a microphone affordance that will call into this
/// gateway once real voice is wired up.
abstract class VoiceGateway {
  Future<void> startListening({required String language});
  Future<void> stopListening();
  Future<void> speak(String text, {required String language});
  Future<void> placeAssistedCall({required String englishScript});
}

class UnimplementedVoiceGateway implements VoiceGateway {
  const UnimplementedVoiceGateway();

  @override
  Future<void> startListening({required String language}) async {}

  @override
  Future<void> stopListening() async {}

  @override
  Future<void> speak(String text, {required String language}) async {}

  @override
  Future<void> placeAssistedCall({required String englishScript}) async {}
}
