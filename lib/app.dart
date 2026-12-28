import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:material_ui/material_ui.dart";

import "core/theme.dart";
import "features/chat/chat_screen.dart";

class ConductorApp extends StatelessWidget {
  const ConductorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      child: MaterialApp(
        title: "Conductor",
        debugShowCheckedModeBanner: false,
        theme: ConductorTheme.light(),
        home: const ChatScreen(),
      ),
    );
  }
}
