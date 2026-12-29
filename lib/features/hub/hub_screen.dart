import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:material_ui/material_ui.dart";

import "../../core/theme.dart";
import "../../features/account/connections_screen.dart";
import "../../features/account/onboarding_screen.dart";
import "../../features/chat/chat_screen.dart";
import "../../features/tasks/state_dmvs.dart";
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
    final profile = ref.watch(profileControllerProvider).profile;
    final es = profile.language == "es";
    final stateName =
        StateDmvs.byCode(profile.stateCode)?.name ?? profile.stateCode;
    final country = ProfileCatalog.country(
      profile.countryCode,
      language: profile.language,
    ).label(profile.language);
    final plugins = PluginCatalog.forProfile(
      language: profile.language,
      stateCode: profile.stateCode,
    );
    final hello = profile.displayName.isEmpty
        ? (es ? "Hola" : "Olá")
        : (es ? "Hola, ${profile.displayName}" : "Olá, ${profile.displayName}");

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
                      const AssistantOrb(size: 42),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text(
                          "Conductor",
                          style: TextStyle(
                            fontFamily: "Fraunces",
                            fontSize: 28,
                            color: ConductorColors.deep,
                          ),
                        ),
                      ),
                      if (!inShell)
                        IconButton(
                          tooltip: es ? "Cuenta" : "Conta",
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
                    style: const TextStyle(
                      fontFamily: "Fraunces",
                      fontSize: 30,
                      color: ConductorColors.deep,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    es
                        ? "Elige una habilidad o un servicio, o entra en una cuenta oficial."
                        : "Escolha uma habilidade ou um serviço, ou entre em uma conta oficial.",
                    style: const TextStyle(height: 1.45, fontSize: 16),
                  ),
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
                      backgroundColor: ConductorColors.sage,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: Text(
                      es ? "Hablar con Conductor" : "Falar com o Conductor",
                    ),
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
                    child: Text(es ? "Cuentas oficiales" : "Contas oficiais"),
                  ),
                  const SizedBox(height: 22),
                  Text(
                    es ? "Habilidades" : "Habilidades",
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: ConductorColors.sage,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...SkillCatalog.all.map(
                    (skill) => _tile(
                      title: skill.title(profile.language),
                      body: skill.body(profile.language),
                      onTap: () => _openChat(
                        context,
                        ref,
                        profile,
                        skill.prompt(profile.language),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    es ? "Servicios" : "Serviços",
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: ConductorColors.sage,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...plugins.map(
                    (plugin) => _tile(
                      title: plugin.title(profile.language),
                      body: plugin.body(profile.language),
                      onTap: () => _openChat(
                        context,
                        ref,
                        profile,
                        plugin.prompt(profile.language),
                      ),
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
        color: ConductorColors.paper,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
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
                  style: const TextStyle(
                    color: ConductorColors.muted,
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
        color: ConductorColors.paper,
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: ConductorColors.line),
      ),
      child: Text(label, style: const TextStyle(fontSize: 13)),
    );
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
