import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:material_ui/material_ui.dart";

import "../../core/config.dart";
import "../../core/copy.dart";
import "../../core/theme.dart";
import "../../features/account/connections_screen.dart";
import "../../features/account/onboarding_screen.dart";
import "../../features/tasks/state_dmvs.dart";
import "../../plugins/plugin_catalog.dart";
import "../../plugins/skill_catalog.dart";
import "../../state/chat_controller.dart";
import "../../state/profile_controller.dart";
import "widgets/ambient_background.dart";
import "widgets/assistant_orb.dart";
import "widgets/composer.dart";
import "widgets/message_bubble.dart";
import "widgets/typing_indicator.dart";

class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key, this.inShell = false});

  final bool inShell;

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final _composer = TextEditingController();
  final _scroll = ScrollController();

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
    _composer.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _send([String? preset]) async {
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
    final state = ref.watch(chatControllerProvider);
    final copy = UiCopy.of(state.language);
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
                              wide: wide,
                              inShell: widget.inShell,
                            ),
                            Expanded(
                              child: _ConversationBody(
                                copy: copy,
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
                                  state.error == "failed"
                                      ? copy.errorRetry
                                      : state.error!,
                                  style: const TextStyle(
                                    color: ConductorColors.clay,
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
                                        style: const TextStyle(
                                          color: ConductorColors.clay,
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
                              color: ConductorColors.ivory,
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
                                    child: Composer(
                                      controller: _composer,
                                      copy: copy,
                                      enabled: !state.isSending,
                                      onSend: _send,
                                      onVoice: () {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(
                                            content: Text(copy.voiceSoon),
                                            behavior: SnackBarBehavior.floating,
                                            margin: const EdgeInsets.fromLTRB(
                                              16,
                                              0,
                                              16,
                                              108,
                                            ),
                                          ),
                                        );
                                      },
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

class _Header extends ConsumerWidget {
  const _Header({
    required this.copy,
    required this.wide,
    required this.inShell,
  });

  final UiCopy copy;
  final bool wide;
  final bool inShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(chatControllerProvider);
    final remote = ref.watch(assistantServiceProvider).usesRemote;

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
                  tooltip: copy.history,
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.arrow_back),
                )
              else if (!wide)
                IconButton(
                  tooltip: copy.history,
                  onPressed: () => _openHistory(context, copy),
                  icon: const Icon(Icons.forum_outlined),
                ),
              if (!compact) ...[
                IconButton(
                  tooltip: state.language == "es"
                      ? "Cuentas y conexiones"
                      : "Contas e conexões",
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
                  tooltip: state.language == "es" ? "Mi perfil" : "Meu perfil",
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const OnboardingScreen(editing: true),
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
                      "Conductor",
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: "Fraunces",
                        fontSize: narrow ? 22 : 26,
                        height: 1,
                        color: ConductorColors.deep,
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
                        style: const TextStyle(
                          color: ConductorColors.muted,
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
                    color: ConductorColors.paper,
                    borderRadius: BorderRadius.circular(99),
                    border: Border.all(color: ConductorColors.line),
                  ),
                  child: Text(
                    remote || AppConfig.hasRemoteBackend
                        ? copy.connectedMode
                        : copy.localMode,
                    style: const TextStyle(
                      fontSize: 11,
                      color: ConductorColors.muted,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
              ],
              if (compact && !inShell)
                PopupMenuButton<String>(
                  tooltip: state.language == "es" ? "Más" : "Mais",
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
                          builder: (_) => const OnboardingScreen(editing: true),
                        ),
                      );
                    }
                  },
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      value: "accounts",
                      child: Text(
                        state.language == "es"
                            ? "Cuentas y conexiones"
                            : "Contas e conexões",
                      ),
                    ),
                    PopupMenuItem(
                      value: "profile",
                      child: Text(
                        state.language == "es" ? "Mi perfil" : "Meu perfil",
                      ),
                    ),
                  ],
                ),
              _LanguageToggle(language: state.language),
            ],
          );
        },
      ),
    );
  }

  void _openHistory(BuildContext context, UiCopy copy) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: ConductorColors.paper,
      showDragHandle: true,
      builder: (context) =>
          SizedBox(height: 560, child: _HistoryRail(copy: copy, inSheet: true)),
    );
  }
}

class _LanguageToggle extends ConsumerWidget {
  const _LanguageToggle({required this.language});

  final String language;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: ConductorColors.paper,
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: ConductorColors.line),
      ),
      child: Row(
        children: [
          _LangChip(
            label: "PT",
            selected: language == "pt",
            onTap: () =>
                ref.read(chatControllerProvider.notifier).setLanguage("pt"),
          ),
          _LangChip(
            label: "ES",
            selected: language == "es",
            onTap: () =>
                ref.read(chatControllerProvider.notifier).setLanguage("es"),
          ),
        ],
      ),
    );
  }
}

class _LangChip extends StatelessWidget {
  const _LangChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? ConductorColors.sage : Colors.transparent,
          borderRadius: BorderRadius.circular(99),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : ConductorColors.muted,
            fontWeight: FontWeight.w700,
            fontSize: 12,
          ),
        ),
      ),
    );
  }
}

class _ConversationBody extends ConsumerWidget {
  const _ConversationBody({
    required this.copy,
    required this.scroll,
    required this.onSuggestion,
  });

  final UiCopy copy;
  final ScrollController scroll;
  final Future<void> Function(String text) onSuggestion;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(chatControllerProvider);

    if (!state.ready) {
      return const Center(
        child: CircularProgressIndicator(color: ConductorColors.sage),
      );
    }

    if (state.messages.isEmpty && !state.isSending) {
      final narrow = MediaQuery.sizeOf(context).width < 380;
      return ListView(
        padding: EdgeInsets.fromLTRB(24, narrow ? 8 : 24, 24, 12),
        children: [
          SizedBox(height: narrow ? 4 : 24),
          Center(child: AssistantOrb(size: narrow ? 72 : 108)),
          SizedBox(height: narrow ? 14 : 22),
          Text(
            copy.emptyTitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: "Fraunces",
              fontSize: narrow ? 28 : 32,
              color: ConductorColors.deep,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            copy.emptyBody,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: ConductorColors.muted,
              height: 1.5,
              fontSize: 16,
            ),
          ),
          SizedBox(height: narrow ? 18 : 28),
          Text(
            copy.tryExample,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              color: ConductorColors.sage,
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
          copy: UiCopy.of(message.language ?? state.language),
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
    return Material(
      color: ConductorColors.paper,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: ConductorColors.line),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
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
    return SizedBox(
      height: 42,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: suggestions.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final text = suggestions[index];
          return ActionChip(
            label: Text(text),
            onPressed: onTap == null ? null : () => onTap!(text),
            backgroundColor: ConductorColors.paper,
            side: const BorderSide(color: ConductorColors.line),
          );
        },
      ),
    );
  }
}

class _HistoryRail extends ConsumerWidget {
  const _HistoryRail({required this.copy, this.inSheet = false});

  final UiCopy copy;
  final bool inSheet;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(chatControllerProvider);
    final profile = ref.watch(profileControllerProvider).profile;
    final es = profile.language == "es";
    final plugins = PluginCatalog.forProfile(
      language: profile.language,
      stateCode: profile.stateCode,
    );
    return Material(
      color: ConductorColors.paper.withValues(alpha: inSheet ? 1 : 0.72),
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: inSheet
              ? null
              : const Border(right: BorderSide(color: ConductorColors.line)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 8),
              child: Text(
                copy.history,
                style: const TextStyle(fontFamily: "Fraunces", fontSize: 22),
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
                        style: const TextStyle(color: ConductorColors.muted),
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
                  _railLabel(es ? "Habilidades" : "Habilidades"),
                  ...SkillCatalog.all.map(
                    (skill) => ListTile(
                      title: Text(skill.title(profile.language)),
                      onTap: () => _startPrompt(
                        context,
                        ref,
                        skill.prompt(profile.language),
                      ),
                    ),
                  ),
                  _railLabel(es ? "Servicios" : "Serviços"),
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
                    title: Text(
                      es ? "Cuentas y conexiones" : "Contas e conexões",
                    ),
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
        style: const TextStyle(
          fontWeight: FontWeight.w700,
          color: ConductorColors.sage,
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
