import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:material_ui/material_ui.dart";

import "../../core/legal_links.dart";
import "../../core/locale_config.dart";
import "../../core/theme.dart";
import "../../features/guide/legal_disclaimer.dart";
import "../../features/tasks/state_dmvs.dart";
import "../../l10n/strings.dart";
import "../../services/account_deletion.dart";
import "../../state/auth_controller.dart";
import "../../state/profile_controller.dart";
import "../../state/theme_controller.dart";
import "onboarding_screen.dart";

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ElpisColors.depend(context);
    final profile = ref.watch(profileControllerProvider).profile;
    final appearance = ref.watch(themeControllerProvider);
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
            style: TextStyle(
              fontFamily: "Inter",
              fontSize: 28,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.4,
              color: ElpisColors.deep,
            ),
          ),
          if (email != null) ...[
            const SizedBox(height: 6),
            Text(email, style: TextStyle(color: ElpisColors.muted)),
          ],
          const SizedBox(height: 22),
          Text(
            l10n.settings,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: ElpisColors.sage,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.settingsLanguageHelp,
            style: TextStyle(color: ElpisColors.muted, height: 1.4),
          ),
          const SizedBox(height: 12),
          Text(
            l10n.language,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
          ),
          const SizedBox(height: 8),
          for (final language in LocaleConfig.languages)
            _choice(
              key: Key("settings-language-${language.code}"),
              label: language.nativeName,
              selected: profile.language == language.code,
              onTap: () => ref
                  .read(profileControllerProvider.notifier)
                  .setLanguage(language.code),
            ),
          const SizedBox(height: 16),
          Text(
            l10n.appearance,
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.appearanceHelp,
            style: TextStyle(color: ElpisColors.muted, height: 1.4),
          ),
          const SizedBox(height: 8),
          _choice(
            key: const Key("settings-theme-system"),
            label: l10n.themeSystem,
            selected: appearance == ElpisAppearance.system,
            onTap: () => ref
                .read(themeControllerProvider.notifier)
                .setAppearance(ElpisAppearance.system),
          ),
          _choice(
            key: const Key("settings-theme-light"),
            label: l10n.themeLight,
            selected: appearance == ElpisAppearance.light,
            onTap: () => ref
                .read(themeControllerProvider.notifier)
                .setAppearance(ElpisAppearance.light),
          ),
          _choice(
            key: const Key("settings-theme-dark"),
            label: l10n.themeDark,
            selected: appearance == ElpisAppearance.dark,
            onTap: () => ref
                .read(themeControllerProvider.notifier)
                .setAppearance(ElpisAppearance.dark),
          ),
          _choice(
            key: const Key("settings-theme-elpis"),
            label: l10n.themeElpis,
            selected: appearance == ElpisAppearance.elpis,
            onTap: () => ref
                .read(themeControllerProvider.notifier)
                .setAppearance(ElpisAppearance.elpis),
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
            child: Text(l10n.editProfile),
          ),
          const SizedBox(height: 12),
          Text(
            l10n.profileSavedHelp,
            style: TextStyle(color: ElpisColors.muted, height: 1.4),
          ),
          const SizedBox(height: 8),
          LegalDisclaimer(language: profile.language, immigration: true),
          const SizedBox(height: 8),
          LegalLinks(language: profile.language),
          if (ref.watch(authControllerProvider).signedIn) ...[
            const SizedBox(height: 28),
            Text(
              l10n.deleteAccount,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: ElpisColors.sage,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.deleteAccountHelp,
              style: TextStyle(color: ElpisColors.muted, height: 1.4),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              key: const Key("settings-delete-account"),
              onPressed: () => _confirmDeleteAccount(context, l10n),
              child: Text(l10n.deleteAccount),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _confirmDeleteAccount(
    BuildContext context,
    AppLocalizations l10n,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(l10n.deleteAccountConfirmTitle),
          content: Text(l10n.deleteAccountConfirmBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(l10n.deleteAccountCancel),
            ),
            FilledButton(
              key: const Key("settings-delete-account-confirm"),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(l10n.deleteAccountConfirm),
            ),
          ],
        );
      },
    );
    if (confirmed != true || !context.mounted) return;

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        content: Row(
          children: [
            const CircularProgressIndicator(),
            const SizedBox(width: 16),
            Expanded(child: Text(l10n.deleteAccountBusy)),
          ],
        ),
      ),
    );

    final result = await const AccountDeletion().deleteCurrentAccount();
    if (!context.mounted) return;
    Navigator.of(context, rootNavigator: true).pop();
    if (!result.ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.deleteAccountFailed)),
      );
    }
  }

  Widget _choice({
    required Key key,
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: selected ? ElpisColors.sage : ElpisColors.paper,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          key: key,
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Text(
                label,
                style: TextStyle(
                  color: selected ? ElpisColors.onAccent : ElpisColors.ink,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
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
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: ElpisColors.line),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: TextStyle(color: ElpisColors.muted),
              ),
            ),
            Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}
