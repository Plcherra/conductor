import "package:material_ui/material_ui.dart";

import "../../../core/theme.dart";

class ConnectionCardShell extends StatelessWidget {
  const ConnectionCardShell({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    ElpisColors.depend(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: ElpisColors.paper,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: ElpisColors.line),
        ),
        child: child,
      ),
    );
  }
}
