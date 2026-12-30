import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:material_ui/material_ui.dart";

import "../../core/theme.dart";
import "../../features/account/connections_screen.dart";
import "../../features/account/profile_screen.dart";
import "../../features/chat/chat_screen.dart";
import "../../features/hub/hub_screen.dart";
import "../../l10n/strings.dart";
import "../../state/profile_controller.dart";
import "../../state/shell_controller.dart";

class AppShell extends ConsumerWidget {
  const AppShell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ElpisColors.depend(context);
    final profile = ref.watch(profileControllerProvider).profile;
    final tab = ref.watch(shellTabProvider);
    final wide = MediaQuery.sizeOf(context).width >= 980;
    final l10n = l10nFor(profile.language);

    final pages = [
      const ChatScreen(inShell: true),
      const HubScreen(inShell: true),
      ConnectionsScreen(
        language: profile.language,
        stateCode: profile.stateCode,
        inShell: true,
      ),
      const ProfileScreen(),
    ];

    if (wide) {
      return const ChatScreen();
    }

    return Scaffold(
      backgroundColor: ElpisColors.ivory,
      body: IndexedStack(index: tab, children: pages),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: ElpisColors.line)),
        ),
        child: NavigationBar(
          selectedIndex: tab,
          onDestinationSelected: (index) =>
              ref.read(shellTabProvider.notifier).open(index),
          backgroundColor: ElpisColors.ivory,
          indicatorColor: ElpisColors.sage.withValues(alpha: 0.12),
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.chat_bubble_outline),
              selectedIcon: const Icon(Icons.chat_bubble),
              label: l10n.navChat,
              tooltip: "",
            ),
            NavigationDestination(
              icon: const Icon(Icons.grid_view_outlined),
              selectedIcon: const Icon(Icons.grid_view_rounded),
              label: l10n.navServices,
              tooltip: "",
            ),
            NavigationDestination(
              icon: const Icon(Icons.link),
              selectedIcon: const Icon(Icons.link),
              label: l10n.navAccounts,
              tooltip: "",
            ),
            NavigationDestination(
              icon: const Icon(Icons.person_outline),
              selectedIcon: const Icon(Icons.person),
              label: l10n.navProfile,
              tooltip: "",
            ),
          ],
        ),
      ),
    );
  }
}
