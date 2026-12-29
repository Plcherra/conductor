import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:material_ui/material_ui.dart";

import "../../core/theme.dart";
import "../../features/account/onboarding_screen.dart";
import "../../features/chat/chat_screen.dart";
import "../../features/tasks/state_dmvs.dart";
import "../../models/user_profile.dart";
import "../../plugins/plugin_catalog.dart";
import "../../state/chat_controller.dart";
import "../../state/profile_controller.dart";
import "../chat/widgets/ambient_background.dart";
import "../chat/widgets/assistant_orb.dart";

class HubScreen extends ConsumerWidget {
  const HubScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileControllerProvider).profile;
    final es = profile.language == "es";
    final stateName =
        StateDmvs.byCode(profile.stateCode)?.name ?? profile.stateCode;
    final dialect = ProfileCatalog.dialect(profile.dialect)
        .label(profile.language);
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
                        ? "Conductor es el centro. Elige un servicio y yo te ayudo a prepararlo."
                        : "O Conductor é o centro. Escolha um serviço e eu ajudo você a preparar.",
                    style: const TextStyle(height: 1.45, fontSize: 16),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [_pill(dialect), _pill(stateName)],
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
                  const SizedBox(height: 22),
                  Text(
                    es ? "Servicios" : "Serviços",
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: ConductorColors.sage,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...plugins.map(
                    (plugin) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Material(
                        color: ConductorColors.paper,
                        borderRadius: BorderRadius.circular(20),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(20),
                          onTap: () => _openChat(
                            context,
                            ref,
                            profile,
                            plugin.prompt(profile.language),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  plugin.title(profile.language),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 17,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  plugin.body(profile.language),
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
    final opened = Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const ChatScreen()));
    if (prompt != null) {
      await chat.send(prompt);
    }
    await opened;
  }
}
