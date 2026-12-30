import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:material_ui/material_ui.dart";

import "../../core/legal_links.dart";
import "../../core/locale_config.dart";
import "../../core/theme.dart";
import "../../features/tasks/state_dmvs.dart";
import "../../l10n/strings.dart";
import "../../state/auth_controller.dart";
import "../../state/profile_controller.dart";
import "onboarding_screen.dart";

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileControllerProvider).profile;
    final email = ref.watch(authControllerProvider).email;
    final l10n = l10nFor(profile.language);
    final country = countryLabel(l10n, profile.countryCode);
    final stateName =
        StateDmvs.byCode(profile.stateCode)?.name ?? profile.stateCode;

    return Scaffold(
      backgroundColor: ElpisColors.ivory,
      appBar: AppBar(
        automaticallyImplyLeading: Navigator.of(context).canPop(),
        title: Text(l10n.yourAccount),
        actions: [
          if (ref.watch(authControllerProvider).signedIn)
            TextButton(
              onPressed: () =>
                  ref.read(authControllerProvider.notifier).signOut(),
              child: Text(l10n.signOut),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        children: [
          Text(
            profile.displayName.isEmpty ? l10n.yourProfile : profile.displayName,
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
          const SizedBox(height: 22),
          Text(
            l10n.settings,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              color: ElpisColors.sage,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.settingsLanguageHelp,
            style: const TextStyle(color: ElpisColors.muted, height: 1.4),
          ),
          const SizedBox(height: 12),
          Text(
            l10n.language,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
          ),
          const SizedBox(height: 8),
          for (final language in LocaleConfig.languages)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Material(
                color: profile.language == language.code
                    ? ElpisColors.sage
                    : ElpisColors.paper,
                borderRadius: BorderRadius.circular(16),
                child: InkWell(
                  key: Key("settings-language-${language.code}"),
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => ref
                      .read(profileControllerProvider.notifier)
                      .setLanguage(language.code),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    child: Text(
                      language.nativeName,
                      style: TextStyle(
                        color: profile.language == language.code
                            ? Colors.white
                            : ElpisColors.ink,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          const SizedBox(height: 8),
          _row(l10n.country, country),
          _row(l10n.state, stateName),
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
            child: Text(l10n.editProfile),
          ),
          const SizedBox(height: 12),
          Text(
            l10n.profileSavedHelp,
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
