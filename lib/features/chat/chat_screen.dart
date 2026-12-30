import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:material_ui/material_ui.dart";

import "../../core/config.dart";
import "../../core/copy.dart";
import "../../core/theme.dart";
import "../../features/account/connections_screen.dart";
import "../../features/account/profile_screen.dart";
import "../../features/guide/guide_nav.dart";
import "../../features/guide/legal_disclaimer.dart";
import "../../features/guide/phone_helper_screen.dart";
import "../../features/guide/task_guide_screen.dart";
import "../../features/letter/letter_scan_screen.dart";
import "../../features/tasks/state_dmvs.dart";
import "../../l10n/strings.dart";
import "../../plugins/plugin_catalog.dart";
import "../../plugins/skill_catalog.dart";
import "../../services/voice_input.dart";
import "../../state/chat_controller.dart";
import "../../state/profile_controller.dart";
import "widgets/ambient_background.dart";
import "widgets/assistant_orb.dart";
import "widgets/composer.dart";
import "widgets/message_bubble.dart";
import "widgets/typing_indicator.dart";

class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key, this.inShell = false, this.voiceInput});

  final bool inShell;
  final VoiceInput? voiceInput;

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final _composer = TextEditingController();
  final _scroll = ScrollController();
  late final VoiceInput _voice = widget.voiceInput ?? SpeechVoiceInput();
  var _listening = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final profile = ref.read(profileControllerProvider).profile;
      if (profile.completed) {
        ref.read(chatControllerProvider.notifier).setLanguage(profile.language);
      }
    });
  }

  @override
  void dispose() {
    _voice.stop();
    _composer.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _toggleVoice() async {
    final language = ref.read(profileControllerProvider).profile.language;
    final copy = UiCopy.of(language);
    if (_listening) {
      await _voice.stop();
      if (mounted) setState(() => _listening = false);
      return;
    }
    setState(() => _listening = true);
    final result = await _voice.start(
      language: language,
      onText: (text, _) {
        if (!mounted || !_listening) return;
        _composer.value = TextEditingValue(
          text: text,
          selection: TextSelection.collapsed(offset: text.length),
        );
      },
      onDone: () {
        if (mounted) setState(() => _listening = false);
      },
    );
    if (!mounted) return;
    if (!result.started) {
      setState(() => _listening = false);
      final message = result.failure == VoiceInputFailure.denied
          ? copy.voicePermissionDenied
          : copy.voiceUnavailable;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 108),
        ),
      );
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(copy.voiceListening),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 108),
      ),
    );
  }

  Future<void> _send([String? preset]) async {
    if (_listening) {
      await _voice.stop();
      if (mounted) setState(() => _listening = false);
    }
    final text = preset ?? _composer.text;
    if (preset == null) _composer.clear();
    await ref.read(chatControllerProvider.notifier).send(text);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    if (_scroll.hasClients) {
      await _scroll.animateTo(
        _scroll.position.maxScrollExtent + 80,
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    ElpisColors.depend(context);
    final state = ref.watch(chatControllerProvider);
    final profile = ref.watch(profileControllerProvider).profile;
    final language = profile.language;
    final copy = UiCopy.of(language);
    final wide = MediaQuery.sizeOf(context).width >= 980;

    ref.listen(chatControllerProvider, (previous, next) {
      if ((previous?.messages.length ?? 0) != next.messages.length ||
          next.isSending) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (_scroll.hasClients) {
            _scroll.animateTo(
              _scroll.position.maxScrollExtent + 120,
              duration: const Duration(milliseconds: 280),
              curve: Curves.easeOut,
            );
          }
        });
      }
    });

    return Scaffold(
      body: AmbientBackground(
        child: SafeArea(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (wide) SizedBox(width: 300, child: _HistoryRail(copy: copy)),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    return Align(
                      alignment: Alignment.topCenter,
                      child: SizedBox(
                        width: constraints.maxWidth > 760
                            ? 760
                            : constraints.maxWidth,
                        height: constraints.maxHeight,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _Header(
                              copy: copy,
                              language: language,
                              wide: wide,
                              inShell: widget.inShell,
                            ),
                            Expanded(
                              child: _ConversationBody(
                                copy: copy,
                                language: language,
                                scroll: _scroll,
                                onSuggestion: _send,
                              ),
                            ),
                            if (state.error != null)
                              Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  20,
                                  0,
                                  20,
                                  8,
                                ),
                                child: Text(
                                  _chatErrorText(state.error!, language),
                                  style: TextStyle(
                                    color: ElpisColors.clay,
                                  ),
                                ),
                              ),
                            if (state.saveError != null)
                              Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  20,
                                  0,
                                  20,
                                  8,
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        state.saveError == "sync"
                                            ? copy.syncFailed
                                            : copy.saveFailed,
                                        style: TextStyle(
                                          color: ElpisColors.clay,
                                        ),
                                      ),
                                    ),
                                    TextButton(
                                      onPressed: () => ref
                                          .read(chatControllerProvider.notifier)
                                          .retrySave(),
                                      child: Text(copy.retry),
                                    ),
                                  ],
                                ),
                              ),
                            ColoredBox(
                              color: ElpisColors.ivory,
                              child: Column(
                                children: [
                                  if (state.messages.isNotEmpty)
                                    Padding(
                                      padding: const EdgeInsets.fromLTRB(
                                        16,
                                        8,
                                        16,
                                        8,
                                      ),
                                      child: _SuggestionRow(
                                        suggestions: state.suggestions,
                                        onTap: state.isSending ? null : _send,
                                      ),
                                    ),
                                  Padding(
                                    padding: EdgeInsets.fromLTRB(
                                      MediaQuery.sizeOf(context).width < 380
                                          ? 10
                                          : 16,
                                      0,
                                      MediaQuery.sizeOf(context).width < 380
                                          ? 10
                                          : 16,
                                      16,
                                    ),
                                    child: Row(
                                      children: [
                                        IconButton(
                                          tooltip: l10nFor(language).letterTitle,
                                          onPressed: state.isSending
                                              ? null
                                              : () => openLetterScan(
                                                    context,
                                                    inShell: widget.inShell,
                                                  ),
                                          icon: Icon(
                                            Icons.document_scanner_outlined,
                                            color: ElpisColors.muted,
                                          ),
                                        ),
                                        Expanded(
                                          child: Composer(
                                            controller: _composer,
                                            copy: copy,
                                            enabled: !state.isSending,
                                            listening: _listening,
                                            onSend: _send,
                                            onVoice: (state.isSending &&
                                                    !_listening)
                                                ? () {}
                                                : _toggleVoice,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String _chatErrorText(String error, String language) {
  final l10n = l10nFor(language);
  switch (error) {
    case "rate_limited":
      return l10n.chatRateLimited;
    case "message_too_long":
    case "too_long":
      return l10n.chatTooLong;
    case "chat_unavailable":
      return l10n.chatUnavailable;
    case "duplicate_message":
      return l10n.chatDuplicate;
    case "unauthorized":
      return l10n.chatUnauthorized;
    case "failed":
    case "chat_failed":
    case "empty_message":
    case "invalid_message":
    case "method_not_allowed":
      return l10n.errorRetry;
    default:
      return l10n.errorRetry;
  }
}

class _Header extends ConsumerWidget {
  const _Header({
    required this.copy,
    required this.language,
    required this.wide,
    required this.inShell,
  });

  final UiCopy copy;
  final String language;
  final bool wide;
  final bool inShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ElpisColors.depend(context);
    final remote = ref.watch(assistantServiceProvider).usesRemote;
    final l10n = l10nFor(language);
    final phone = MediaQuery.sizeOf(context).width < 980;

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 560;
          final narrow = constraints.maxWidth < 380;
          return Row(
            children: [
              if (Navigator.of(context).canPop())
                IconButton(
                  tooltip: phone ? null : copy.history,
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.arrow_back),
                )
              else if (!wide)
                IconButton(
                  tooltip: phone ? null : copy.history,
                  onPressed: () => _openHistory(context, copy),
                  icon: const Icon(Icons.forum_outlined),
                ),
              if (!compact) ...[
                IconButton(
                  tooltip: phone ? null : l10n.accountsAndConnections,
                  onPressed: () {
                    final profile = ref.read(profileControllerProvider).profile;
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => ConnectionsScreen(
                          language: profile.language,
                          stateCode: profile.stateCode,
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.link),
                ),
                IconButton(
                  tooltip: phone ? null : l10n.myProfile,
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const ProfileScreen(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.person_outline),
                ),
              ],
              if (!narrow) ...[
                const AssistantOrb(size: 36),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.appName,
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: "Inter",
                        fontSize: narrow ? 20 : 22,
                        fontWeight: FontWeight.w600,
                        height: 1,
                        color: ElpisColors.deep,
                      ),
                    ),
                    if (!narrow)
                      Text(
                        compact
                            ? (remote || AppConfig.hasRemoteBackend
                                  ? copy.connectedMode
                                  : copy.localMode)
                            : copy.tagline,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: ElpisColors.muted,
                          fontSize: 13,
                        ),
                      ),
                  ],
                ),
              ),
              if (!compact) ...[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: ElpisColors.paper,
                    borderRadius: BorderRadius.circular(99),
                    border: Border.all(color: ElpisColors.line),
                  ),
                  child: Text(
                    remote || AppConfig.hasRemoteBackend
                        ? copy.connectedMode
                        : copy.localMode,
                    style: TextStyle(
                      fontSize: 11,
                      color: ElpisColors.muted,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
              ],
              if (compact && !inShell)
                PopupMenuButton<String>(
                  tooltip: phone ? null : l10n.more,
                  onSelected: (value) {
                    final profile = ref.read(profileControllerProvider).profile;
                    if (value == "accounts") {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => ConnectionsScreen(
                            language: profile.language,
                            stateCode: profile.stateCode,
                          ),
                        ),
                      );
                    } else {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const ProfileScreen(),
                        ),
                      );
                    }
                  },
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      value: "accounts",
                      child: Text(l10n.accountsAndConnections),
                    ),
                    PopupMenuItem(
                      value: "profile",
                      child: Text(l10n.myProfile),
                    ),
                  ],
                ),
            ],
          );
        },
      ),
    );
  }

  void _openHistory(BuildContext context, UiCopy copy) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: ElpisColors.paper,
      showDragHandle: true,
      builder: (context) =>
          SizedBox(height: 560, child: _HistoryRail(copy: copy, inSheet: true)),
    );
  }
}

class _ConversationBody extends ConsumerWidget {
  const _ConversationBody({
    required this.copy,
    required this.language,
    required this.scroll,
    required this.onSuggestion,
  });

  final UiCopy copy;
  final String language;
  final ScrollController scroll;
  final Future<void> Function(String text) onSuggestion;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ElpisColors.depend(context);
    final state = ref.watch(chatControllerProvider);

    if (!state.ready) {
      return Center(
        child: CircularProgressIndicator(color: ElpisColors.sage),
      );
    }

    if (state.messages.isEmpty && !state.isSending) {
      final narrow = MediaQuery.sizeOf(context).width < 430;
      return ListView(
        padding: EdgeInsets.fromLTRB(24, narrow ? 8 : 24, 24, 36),
        children: [
          SizedBox(height: narrow ? 4 : 24),
          Center(child: AssistantOrb(size: narrow ? 56 : 80)),
          SizedBox(height: narrow ? 10 : 22),
          Text(
            copy.emptyTitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: "Inter",
              fontSize: narrow ? 26 : 28,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.4,
              color: ElpisColors.deep,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            copy.emptyBody,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: ElpisColors.muted,
              height: 1.5,
              fontSize: 16,
            ),
          ),
          SizedBox(height: narrow ? 12 : 28),
          LegalDisclaimer(language: language, compact: true),
          SizedBox(height: narrow ? 12 : 20),
          OutlinedButton.icon(
            onPressed: () => openLetterScan(context, inShell: true),
            icon: const Icon(Icons.document_scanner_outlined),
            label: Text(l10nFor(language).letterTitle),
          ),
          SizedBox(height: narrow ? 12 : 20),
          Text(
            copy.tryExample,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: ElpisColors.sage,
            ),
          ),
          const SizedBox(height: 12),
          for (final text in state.suggestions) ...[
            _ExampleButton(text: text, onTap: () => onSuggestion(text)),
            const SizedBox(height: 8),
          ],
        ],
      );
    }

    return ListView.builder(
      key: const Key("conversation-list"),
      controller: scroll,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      itemCount: state.messages.length + (state.isSending ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == state.messages.length) {
          return Padding(
            padding: const EdgeInsets.only(top: 4, bottom: 12),
            child: TypingIndicator(label: copy.thinking),
          );
        }
        final message = state.messages[index];
        return MessageBubble(
          message: message,
          copy: copy,
          language: language,
        );
      },
    );
  }
}

class _ExampleButton extends StatelessWidget {
  const _ExampleButton({required this.text, required this.onTap});

  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    ElpisColors.depend(context);
    return Material(
      color: ElpisColors.paper,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: ElpisColors.line),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Text(text, style: const TextStyle(height: 1.35)),
        ),
      ),
    );
  }
}

class _SuggestionRow extends StatelessWidget {
  const _SuggestionRow({required this.suggestions, required this.onTap});

  final List<String> suggestions;
  final Future<void> Function(String text)? onTap;

  @override
  Widget build(BuildContext context) {
    ElpisColors.depend(context);
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final text in suggestions)
          ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.sizeOf(context).width - 48,
            ),
            child: ActionChip(
              label: Text(
                text,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              onPressed: onTap == null ? null : () => onTap!(text),
              backgroundColor: ElpisColors.paper,
              side: BorderSide(color: ElpisColors.line),
            ),
          ),
      ],
    );
  }
}

class _HistoryRail extends ConsumerWidget {
  const _HistoryRail({required this.copy, this.inSheet = false});

  final UiCopy copy;
  final bool inSheet;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ElpisColors.depend(context);
    final state = ref.watch(chatControllerProvider);
    final profile = ref.watch(profileControllerProvider).profile;
    final l10n = l10nFor(profile.language);
    final plugins = PluginCatalog.forProfile(
      language: profile.language,
      stateCode: profile.stateCode,
    );
    return Material(
      color: ElpisColors.paper.withValues(alpha: inSheet ? 1 : 0.72),
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: inSheet
              ? null
              : Border(right: BorderSide(color: ElpisColors.line)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 8),
              child: Text(
                copy.history,
                style: TextStyle(
                  fontFamily: "Inter",
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: FilledButton.tonal(
                onPressed: () {
                  ref.read(chatControllerProvider.notifier).startNewChat();
                  if (inSheet) Navigator.of(context).pop();
                },
                child: Text(copy.newChat),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ListView(
                children: [
                  if (state.conversations.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(18),
                      child: Text(
                        copy.historyEmpty,
                        style: TextStyle(color: ElpisColors.muted),
                      ),
                    )
                  else
                    ...state.conversations.map((conversation) {
                      final selected = conversation.id == state.activeId;
                      return ListTile(
                        selected: selected,
                        title: Text(
                          conversation.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Text(conversation.language.toUpperCase()),
                        onTap: () {
                          ref
                              .read(chatControllerProvider.notifier)
                              .openConversation(conversation.id);
                          if (inSheet) Navigator.of(context).pop();
                        },
                      );
                    }),
                  const Divider(),
                  _railLabel(l10n.skills),
                  ...SkillCatalog.all.map(
                    (skill) => ListTile(
                      title: Text(skill.title(profile.language)),
                      onTap: () {
                        if (skillOpensPhoneHelper(skill.id)) {
                          if (inSheet) Navigator.of(context).pop();
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => PhoneHelperScreen(
                                language: profile.language,
                                initialDescription: skill.prompt(
                                  profile.language,
                                ),
                              ),
                            ),
                          );
                          return;
                        }
                        if (skillOpensTaskGuide(skill.id)) {
                          if (inSheet) Navigator.of(context).pop();
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => TaskGuideScreen(
                                language: profile.language,
                                goal: skill.prompt(profile.language),
                              ),
                            ),
                          );
                          return;
                        }
                        _startPrompt(
                          context,
                          ref,
                          skill.prompt(profile.language),
                        );
                      },
                    ),
                  ),
                  _railLabel(l10n.services),
                  ...plugins.map(
                    (plugin) => ListTile(
                      title: Text(plugin.title(profile.language)),
                      onTap: () => _startPrompt(
                        context,
                        ref,
                        plugin.prompt(profile.language),
                      ),
                    ),
                  ),
                  ListTile(
                    leading: const Icon(Icons.link),
                    title: Text(l10n.accountsAndConnections),
                    onTap: () {
                      if (inSheet) Navigator.of(context).pop();
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => ConnectionsScreen(
                            language: profile.language,
                            stateCode: profile.stateCode,
                          ),
                        ),
                      );
                    },
                  ),
                  ListTile(
                    title: Text(
                      StateDmvs.byCode(profile.stateCode)?.name ??
                          profile.stateCode,
                    ),
                    subtitle: Text(profile.displayName),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _railLabel(String label) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 4),
      child: Text(
        label,
        style: TextStyle(
          fontWeight: FontWeight.w700,
          color: ElpisColors.sage,
        ),
      ),
    );
  }

  Future<void> _startPrompt(
    BuildContext context,
    WidgetRef ref,
    String prompt,
  ) async {
    final chat = ref.read(chatControllerProvider.notifier);
    await chat.startNewChat();
    if (inSheet && context.mounted) Navigator.of(context).pop();
    await chat.send(prompt);
  }
}
