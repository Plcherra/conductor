import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:material_ui/material_ui.dart";

import "../../core/copy.dart";
import "../../core/theme.dart";
import "../../state/chat_controller.dart";
import "../../state/profile_controller.dart";
import "chat_errors.dart";
import "widgets/ambient_background.dart";
import "widgets/chat_header.dart";
import "widgets/chat_history_rail.dart";
import "widgets/composer.dart";
import "widgets/conversation_body.dart";
import "widgets/suggestion_row.dart";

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
              if (wide) SizedBox(width: 300, child: ChatHistoryRail(copy: copy)),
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
                            ChatHeader(
                              copy: copy,
                              language: language,
                              wide: wide,
                              inShell: widget.inShell,
                            ),
                            Expanded(
                              child: ConversationBody(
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
                                  chatErrorText(state.error!, language),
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
                                      child: SuggestionRow(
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
