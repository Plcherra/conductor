import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:material_ui/material_ui.dart";

import "../../../core/copy.dart";
import "../../../core/theme.dart";
import "../../../features/account/connections_screen.dart";
import "../../../features/guide/guide_nav.dart";
import "../../../features/guide/phone_helper_screen.dart";
import "../../../features/guide/task_guide_screen.dart";
import "../../../features/tasks/state_dmvs.dart";
import "../../../l10n/strings.dart";
import "../../../plugins/plugin_catalog.dart";
import "../../../plugins/skill_catalog.dart";
import "../../../state/chat_controller.dart";
import "../../../state/profile_controller.dart";

class ChatHistoryRail extends ConsumerWidget {
  const ChatHistoryRail({
    super.key,
    required this.copy,
    this.inSheet = false,
  });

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
