import "package:material_ui/material_ui.dart";

import "../../../core/theme.dart";

class AmbientBackground extends StatelessWidget {
  const AmbientBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    ElpisColors.depend(context);
    return ColoredBox(color: ElpisColors.ivory, child: child);
  }
}
