import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:material_ui/material_ui.dart";

import "../../core/theme.dart";
import "../../features/account/connections_screen.dart";
import "../../features/account/profile_screen.dart";
import "../../features/chat/chat_screen.dart";
import "../../features/hub/hub_screen.dart";
import "../../state/profile_controller.dart";
import "../../state/shell_controller.dart";

class AppShell extends ConsumerWidget {
  const AppShell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileControllerProvider).profile;
    final tab = ref.watch(shellTabProvider);
    final wide = MediaQuery.sizeOf(context).width >= 980;
    final es = profile.language == "es";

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
      backgroundColor: ConductorColors.ivory,
      body: IndexedStack(index: tab, children: pages),
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: ConductorColors.line)),
        ),
        child: NavigationBar(
          selectedIndex: tab,
          onDestinationSelected: (index) =>
              ref.read(shellTabProvider.notifier).open(index),
          backgroundColor: ConductorColors.paper,
          indicatorColor: ConductorColors.sage.withValues(alpha: 0.16),
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.chat_bubble_outline),
              selectedIcon: const Icon(Icons.chat_bubble),
              label: es ? "Chat" : "Conversa",
            ),
            NavigationDestination(
              icon: const Icon(Icons.grid_view_outlined),
              selectedIcon: const Icon(Icons.grid_view_rounded),
              label: es ? "Servicios" : "Serviços",
            ),
            NavigationDestination(
              icon: const Icon(Icons.link),
              selectedIcon: const Icon(Icons.link),
              label: es ? "Cuentas" : "Contas",
            ),
            NavigationDestination(
              icon: const Icon(Icons.person_outline),
              selectedIcon: const Icon(Icons.person),
              label: es ? "Cuenta" : "Conta",
            ),
          ],
        ),
      ),
    );
  }
}
