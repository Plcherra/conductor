import "package:flutter_riverpod/flutter_riverpod.dart";

import "../core/locale_config.dart";
import "../l10n/strings.dart";
import "../models/chat_message.dart";
import "../models/conversation.dart";
import "../services/assistant_service.dart";
import "../services/detect.dart";
import "../services/history_store.dart";
import "../services/sync_failure.dart";
import "auth_controller.dart";
import "profile_controller.dart";

final assistantServiceProvider = Provider<AssistantService>(
  (ref) => AssistantService(),
);
final historyStoreProvider = Provider<HistoryStore>((ref) => HistoryStore());

final chatControllerProvider = NotifierProvider<ChatController, ChatState>(
  ChatController.new,
);

class ChatState {
  const ChatState({
    required this.language,
    required this.conversations,
    required this.activeId,
    required this.isSending,
    required this.ready,
    this.error,
    this.saveError,
  });

  final String language;
  final List<Conversation> conversations;
  final String? activeId;
  final bool isSending;
  final bool ready;
  final String? error;
  final String? saveError;

  Conversation? get active {
    if (activeId == null) return null;
    for (final conversation in conversations) {
      if (conversation.id == activeId) return conversation;
    }
    return null;
  }

  List<ChatMessage> get messages => active?.messages ?? const [];

  List<String> get suggestions {
    for (final message in messages.reversed) {
      if (!message.isUser &&
          message.suggestions.isNotEmpty &&
          LocaleConfig.normalize(message.language) == language) {
        return message.suggestions;
      }
    }
    final l10n = l10nFor(language);
    return [
      l10n.suggestPlate,
      language == "es" ? l10n.suggestClinic : l10n.suggestLicense,
      l10n.suggestMychart,
      l10n.suggestUscis,
    ];
  }

  ChatState copyWith({
    String? language,
    List<Conversation>? conversations,
    String? activeId,
    bool clearActive = false,
    bool? isSending,
    bool? ready,
    String? error,
    bool clearError = false,
    String? saveError,
    bool clearSaveError = false,
  }) {
    return ChatState(
      language: language ?? this.language,
      conversations: conversations ?? this.conversations,
      activeId: clearActive ? null : (activeId ?? this.activeId),
      isSending: isSending ?? this.isSending,
      ready: ready ?? this.ready,
      error: clearError ? null : (error ?? this.error),
      saveError: clearSaveError ? null : (saveError ?? this.saveError),
    );
  }
}

class ChatController extends Notifier<ChatState> {
  @override
  ChatState build() {
    ref.listen(authControllerProvider, (previous, next) {
      if (previous?.signedIn != next.signedIn ||
          previous?.email != next.email) {
        Future<void>.microtask(_restore);
      }
    });
    ref.listen(profileControllerProvider, (previous, next) {
      final language = LocaleConfig.normalize(next.profile.language);
      if (state.language != language) {
        state = state.copyWith(language: language);
      }
    });
    Future<void>.microtask(_restore);
    return const ChatState(
      language: "pt",
      conversations: [],
      activeId: null,
      isSending: false,
      ready: false,
    );
  }

  Future<void> _restore() async {
    final auth = ref.read(authControllerProvider);
    if (auth.requiresAccount && !auth.signedIn) {
      state = state.copyWith(
        conversations: const [],
        clearActive: true,
        ready: true,
      );
      return;
    }
    final snapshot = await ref.read(historyStoreProvider).load();
    final conversations = snapshot.conversations;
    final profileLanguage = LocaleConfig.normalize(
      ref.read(profileControllerProvider).profile.language,
    );
    state = state.copyWith(
      conversations: conversations,
      activeId: conversations.isEmpty ? null : conversations.first.id,
      language: profileLanguage,
      ready: true,
      saveError: snapshot.syncFailed ? "sync" : null,
      clearSaveError: !snapshot.syncFailed,
    );
  }

  Future<void> retrySave() async {
    try {
      await ref.read(historyStoreProvider).save(state.conversations);
      if (state.saveError == "sync") {
        await _restore();
        return;
      }
      state = state.copyWith(clearSaveError: true);
    } on SyncFailure {
      state = state.copyWith(saveError: state.saveError ?? "save");
    }
  }

  Future<void> setLanguage(String language) async {
    final next = LocaleConfig.normalize(language);
    state = state.copyWith(language: next);
  }

  Future<void> startNewChat() async {
    state = state.copyWith(clearActive: true, clearError: true);
  }

  Future<void> openConversation(String id) async {
    Conversation? match;
    for (final conversation in state.conversations) {
      if (conversation.id == id) match = conversation;
    }
    if (match == null) return;
    state = state.copyWith(
      activeId: id,
      clearError: true,
    );
  }

  Future<void> send(
    String raw, {
    String? gmailMessageId,
    String? taskPlanId,
  }) async {
    final text = raw.trim();
    if (text.isEmpty || state.isSending) return;
    if (text.length > 4000) {
      state = state.copyWith(error: "too_long");
      return;
    }

    final language = LocaleConfig.normalize(
      ref.read(profileControllerProvider).profile.language,
    );
    if (state.language != language) {
      state = state.copyWith(language: language);
    }

    final now = DateTime.now();
    var conversation =
        state.active ??
        Conversation(
          id: "c-${now.microsecondsSinceEpoch}",
          title: text,
          language: language,
          updatedAt: now,
          messages: const [],
        );

    final userMessage = ChatMessage(
      id: "m-${now.microsecondsSinceEpoch}",
      role: MessageRole.user,
      text: text,
      createdAt: now,
      language: language,
    );
    final assistantMessageId = "m-${now.microsecondsSinceEpoch + 1}";

    conversation = conversation.copyWith(
      title: conversation.messages.isEmpty ? text : conversation.title,
      messages: [...conversation.messages, userMessage],
      updatedAt: now,
    );

    state = state.copyWith(
      conversations: _upsert(conversation),
      activeId: conversation.id,
      isSending: true,
      clearError: true,
    );

    try {
      final profile = ref.read(profileControllerProvider).profile;
      final reply = await ref
          .read(assistantServiceProvider)
          .send(
            message: text,
            language: language,
            history: conversation.messages,
            conversationId: conversation.id,
            userMessageId: userMessage.id,
            assistantMessageId: assistantMessageId,
            profileState: profile.stateCode,
            dialect: profile.dialect,
            countryCode: profile.countryCode,
            gmailMessageId: gmailMessageId,
            taskPlanId: taskPlanId,
          );

      final assistantMessage = ChatMessage(
        id: reply.assistantMessageId ?? assistantMessageId,
        role: MessageRole.assistant,
        text: reply.reply,
        createdAt: DateTime.now(),
        nextSteps: reply.nextSteps,
        englishScript: reply.englishScript,
        suggestions: reply.suggestions,
        intent: reply.intent == "general_help"
            ? detectIntent(text)
            : reply.intent,
        language: language,
        state: reply.state ?? profile.stateCode,
      );

      conversation = conversation.copyWith(
        language: language,
        messages: [...conversation.messages, assistantMessage],
        updatedAt: DateTime.now(),
      );

      state = state.copyWith(
        language: language,
        conversations: _upsert(conversation),
        isSending: false,
        error: reply.warning,
      );
      try {
        await ref.read(historyStoreProvider).save(state.conversations);
        state = state.copyWith(clearSaveError: true);
      } on SyncFailure {
        state = state.copyWith(saveError: "save");
      }
    } on ChatFailure catch (failure) {
      state = state.copyWith(isSending: false, error: failure.code);
    } catch (_) {
      state = state.copyWith(isSending: false, error: "failed");
    }
  }

  List<Conversation> _upsert(Conversation conversation) {
    final next = [
      conversation,
      ...state.conversations.where((item) => item.id != conversation.id),
    ];
    next.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return next;
  }
}
