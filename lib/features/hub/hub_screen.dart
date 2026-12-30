import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:material_ui/material_ui.dart";

import "../../core/theme.dart";
import "../../features/account/connections_screen.dart";
import "../../features/account/onboarding_screen.dart";
import "../../features/chat/chat_screen.dart";
import "../../features/guide/guide_copy.dart";
import "../../features/guide/guide_nav.dart";
import "../../features/guide/legal_disclaimer.dart";
import "../../features/guide/phone_helper_screen.dart";
import "../../features/guide/task_guide_screen.dart";
import "../../features/letter/letter_scan_screen.dart";
import "../../features/tasks/state_dmvs.dart";
import "../../l10n/strings.dart";
import "../../models/user_profile.dart";
import "../../plugins/plugin_catalog.dart";
import "../../plugins/skill_catalog.dart";
import "../../state/chat_controller.dart";
import "../../state/profile_controller.dart";
import "../../state/shell_controller.dart";
import "../chat/widgets/ambient_background.dart";
import "../chat/widgets/assistant_orb.dart";

class HubScreen extends ConsumerWidget {
  const HubScreen({super.key, this.inShell = false});

  final bool inShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ElpisColors.depend(context);
    final profile = ref.watch(profileControllerProvider).profile;
    final l10n = l10nFor(profile.language);
    final stateName =
        StateDmvs.byCode(profile.stateCode)?.name ?? profile.stateCode;
    final country = countryLabel(l10n, profile.countryCode);
    final plugins = PluginCatalog.forProfile(
      language: profile.language,
      stateCode: profile.stateCode,
    );
    final hello = profile.displayName.isEmpty
        ? l10n.hello
        : l10n.helloName(profile.displayName);

    return Scaffold(
      body: AmbientBackground(
        child: SafeArea(
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
                children: [
                  Row(
                    children: [
                      const AssistantOrb(size: 28),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          l10n.appName,
                          style: TextStyle(
                            fontFamily: "Inter",
                            fontSize: 28,
                            color: ElpisColors.deep,
                          ),
                        ),
                      ),
                      if (!inShell)
                        IconButton(
                          tooltip: l10n.navProfile,
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) =>
                                    const OnboardingScreen(editing: true),
                              ),
                            );
                          },
                          icon: const Icon(Icons.person_outline),
                        ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Text(
                    hello,
                    style: TextStyle(
                      fontFamily: "Inter",
                      fontSize: 30,
                      color: ElpisColors.deep,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.hubIntro,
                    style: const TextStyle(height: 1.45, fontSize: 16),
                  ),
                  const SizedBox(height: 12),
                  LegalDisclaimer(language: profile.language),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [_pill(country), _pill(stateName)],
                  ),
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: () => _openChat(context, ref, profile, null),
                    style: FilledButton.styleFrom(
                      backgroundColor: ElpisColors.sage,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: Text(l10n.talkToElpis),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: () {
                      if (inShell) {
                        ref
                            .read(shellTabProvider.notifier)
                            .open(ShellTabController.accounts);
                        return;
                      }
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => ConnectionsScreen(
                            language: profile.language,
                            stateCode: profile.stateCode,
                          ),
                        ),
                      );
                    },
                    child: Text(l10n.officialAccounts),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () => openLetterScan(context, inShell: inShell),
                    icon: const Icon(Icons.document_scanner_outlined),
                    label: Text(l10n.letterTitle),
                  ),
                  const SizedBox(height: 22),
                  Text(
                    l10n.skills,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: ElpisColors.sage,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...SkillCatalog.all.map(
                    (skill) => _tile(
                      title: skill.title(profile.language),
                      body: skill.body(profile.language),
                      onTap: () => _openSkill(
                        context,
                        ref,
                        profile,
                        skill.id,
                        skill.prompt(profile.language),
                      ),
                    ),
                  ),
                  _tile(
                    title: GuideCopy.of(profile.language).makeChecklist,
                    body: GuideCopy.of(profile.language).goalLabel,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => TaskStartScreen(
                            language: profile.language,
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l10n.services,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: ElpisColors.sage,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...plugins.map(
                    (plugin) => _tile(
                      title: plugin.title(profile.language),
                      body: plugin.body(profile.language),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => TaskGuideScreen(
                              language: profile.language,
                              goal: plugin.prompt(profile.language),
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
        ),
      ),
    );
  }

  Widget _tile({
    required String title,
    required String body,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: ElpisColors.paper,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 17,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  body,
                  style: TextStyle(
                    color: ElpisColors.muted,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _pill(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: ElpisColors.paper,
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: ElpisColors.line),
      ),
      child: Text(label, style: const TextStyle(fontSize: 13)),
    );
  }

  Future<void> _openSkill(
    BuildContext context,
    WidgetRef ref,
    UserProfile profile,
    String skillId,
    String prompt,
  ) async {
    if (skillOpensPhoneHelper(skillId)) {
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => PhoneHelperScreen(
            language: profile.language,
            initialDescription: prompt,
          ),
        ),
      );
      return;
    }
    if (skillOpensTaskGuide(skillId)) {
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => TaskGuideScreen(
            language: profile.language,
            goal: prompt,
          ),
        ),
      );
      return;
    }
    await _openChat(context, ref, profile, prompt);
  }

  Future<void> _openChat(
    BuildContext context,
    WidgetRef ref,
    UserProfile profile,
    String? prompt,
  ) async {
    final chat = ref.read(chatControllerProvider.notifier);
    await chat.setLanguage(profile.language);
    if (prompt != null) {
      await chat.startNewChat();
    }
    if (!context.mounted) return;
    if (inShell) {
      ref.read(shellTabProvider.notifier).open(ShellTabController.chat);
      if (prompt != null) await chat.send(prompt);
      return;
    }
    final opened = Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const ChatScreen()));
    if (prompt != null) {
      await chat.send(prompt);
    }
    await opened;
  }
}
