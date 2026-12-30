import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:material_ui/material_ui.dart";

import "../../../core/copy.dart";
import "../../../core/theme.dart";
import "../../../features/account/connections_screen.dart";
import "../../../features/account/profile_screen.dart";
import "../../../l10n/strings.dart";
import "../../../state/chat_controller.dart";
import "../../../state/profile_controller.dart";
import "assistant_orb.dart";
import "chat_history_rail.dart";

class ChatHeader extends ConsumerWidget {
  const ChatHeader({
    super.key,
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
                            ? (remote ? copy.connectedMode : copy.localMode)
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
                    remote ? copy.connectedMode : copy.localMode,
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
      builder: (context) => SizedBox(
        height: 560,
        child: ChatHistoryRail(copy: copy, inSheet: true),
      ),
    );
  }
}
