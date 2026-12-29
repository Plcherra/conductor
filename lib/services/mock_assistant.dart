import "../features/tasks/state_dmvs.dart";
import "../l10n/assistant_packs.dart";
import "../l10n/strings.dart";
import "../models/assistant_reply.dart";
import "../models/chat_message.dart";
import "../models/user_profile.dart";
import "detect.dart";

class MockAssistant {
  const MockAssistant();

  Future<AssistantReply> respond({
    required String message,
    required String language,
    List<ChatMessage> history = const [],
    String? profileState,
    String? dialect,
    String? countryCode,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 850));
    var intent = detectIntent(message);
    var state = detectStateCode(message);
    final mentionsMassachusetts = RegExp(
      r"rmv|massachusetts|mass\.gov|myrmv",
      caseSensitive: false,
    ).hasMatch(message);
    if (profileState != null &&
        profileState != "MA" &&
        !mentionsMassachusetts &&
        (intent == "rmv_renewal" || intent == "rmv_appointment")) {
      intent = "dmv_other";
      state = profileState;
    }
    if (intent == "dmv_other" && state == null) {
      state = profileState;
    }
    return buildReply(
      message: message,
      language: language,
      intent: intent,
      history: history,
      state: state,
      dialect: dialect,
      countryCode: countryCode,
    );
  }

  AssistantReply welcome(String language) {
    return buildReply(
      message: "hello",
      language: language,
      intent: "greeting",
    );
  }

  AssistantReply buildReply({
    required String message,
    required String language,
    required String intent,
    List<ChatMessage> history = const [],
    String? state,
    String? dialect,
    String? countryCode,
  }) {
    final lang = LocaleConfig.normalize(language);
    final l10n = l10nFor(lang);
    final pack = assistantPack(lang, intent);
    final resolvedState = state ?? detectStateCode(message);
    final wantsScript = RegExp(
      r"ingl[eê]s|english|liga[cç][aã]o|llamada|roteiro|guion|script|o que eu digo|qu[eé] digo|what (do|should) i say",
      caseSensitive: false,
    ).hasMatch(message);

    var reply = pack.reply;
    if ((countryCode != null && countryCode.isNotEmpty) ||
        (dialect != null && dialect.isNotEmpty)) {
      final country = countryLabel(
        l10n,
        countryCode ?? ProfileCatalog.countryForDialect(dialect!),
      );
      reply = "$reply\n\n${l10n.profileUsing(country)}";
    }
    if (intent == "dmv_other") {
      final stateName = StateDmvs.byCode(resolvedState)?.name;
      if (stateName != null) {
        reply = "${l10n.dmvOtherLead(stateName)}\n\n$reply";
      }
    }
    if (wantsScript && pack.englishScript != null) {
      reply = l10n.scriptIntro;
    }

    return AssistantReply(
      language: lang,
      intent: intent,
      reply: reply,
      nextSteps: pack.nextSteps,
      englishScript: pack.englishScript,
      suggestions: pack.suggestions,
      source: "mock",
      state: resolvedState,
    );
  }
}
