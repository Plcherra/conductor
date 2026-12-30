import "package:material_ui/material_ui.dart";

import "../../../core/horizon_mark.dart";

class AssistantOrb extends StatelessWidget {
  const AssistantOrb({super.key, this.size = 88, this.thinking = false});

  final double size;
  final bool thinking;

  @override
  Widget build(BuildContext context) {
    return HorizonMark(size: size);
  }
}
