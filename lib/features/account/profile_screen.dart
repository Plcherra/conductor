import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:material_ui/material_ui.dart";

import "../../core/legal_links.dart";
import "../../core/theme.dart";
import "../../features/tasks/state_dmvs.dart";
import "../../models/user_profile.dart";
import "../../state/auth_controller.dart";
import "../../state/profile_controller.dart";
import "onboarding_screen.dart";

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileControllerProvider).profile;
    final email = ref.watch(authControllerProvider).email;
    final es = profile.language == "es";
    final country = ProfileCatalog.country(
      profile.countryCode,
      language: profile.language,
    ).label(profile.language);
    final stateName =
        StateDmvs.byCode(profile.stateCode)?.name ?? profile.stateCode;

    return Scaffold(
      backgroundColor: ElpisColors.ivory,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(es ? "Tu cuenta" : "Sua conta"),
        actions: [
          if (ref.watch(authControllerProvider).signedIn)
            TextButton(
              onPressed: () =>
                  ref.read(authControllerProvider.notifier).signOut(),
              child: Text(es ? "Salir" : "Sair"),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        children: [
          Text(
            profile.displayName.isEmpty
                ? (es ? "Tu perfil" : "Seu perfil")
                : profile.displayName,
            style: const TextStyle(
              fontFamily: "Fraunces",
              fontSize: 32,
              color: ElpisColors.deep,
            ),
          ),
          if (email != null) ...[
            const SizedBox(height: 6),
            Text(email, style: const TextStyle(color: ElpisColors.muted)),
          ],
          const SizedBox(height: 18),
          _row(es ? "Idioma" : "Idioma", es ? "Español" : "Português"),
          _row(es ? "País" : "País", country),
          _row(es ? "Estado" : "Estado", stateName),
          const SizedBox(height: 18),
          FilledButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const OnboardingScreen(editing: true),
                ),
              );
            },
            style: FilledButton.styleFrom(
              backgroundColor: ElpisColors.sage,
            ),
            child: Text(es ? "Editar perfil" : "Editar perfil"),
          ),
          const SizedBox(height: 12),
          Text(
            es
                ? "Elpis guarda este perfil en tu cuenta. Nunca pide la contraseña de otros sitios."
                : "O Elpis guarda este perfil na sua conta. Ele nunca pede a senha de outros sites.",
            style: const TextStyle(color: ElpisColors.muted, height: 1.4),
          ),
          const SizedBox(height: 8),
          LegalLinks(language: profile.language),
        ],
      ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: ElpisColors.paper,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: ElpisColors.line),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: const TextStyle(color: ElpisColors.muted),
              ),
            ),
            Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
          ],
        ),
      ),
    );
  }
}
