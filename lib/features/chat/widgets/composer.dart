import "package:material_ui/material_ui.dart";

import "../../../core/copy.dart";
import "../../../core/theme.dart";

class Composer extends StatelessWidget {
  const Composer({
    super.key,
    required this.controller,
    required this.copy,
    required this.enabled,
    required this.onSend,
    required this.onVoice,
  });

  final TextEditingController controller;
  final UiCopy copy;
  final bool enabled;
  final VoidCallback onSend;
  final VoidCallback onVoice;

  @override
  Widget build(BuildContext context) {
    final narrow = MediaQuery.sizeOf(context).width < 380;
    return Container(
      padding: EdgeInsets.fromLTRB(narrow ? 6 : 12, 10, narrow ? 8 : 12, 12),
      decoration: BoxDecoration(
        color: ConductorColors.paper.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: ConductorColors.line),
        boxShadow: [
          BoxShadow(
            color: ConductorColors.deep.withValues(alpha: 0.06),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          IconButton(
            tooltip: copy.voiceSoon,
            onPressed: onVoice,
            visualDensity: narrow
                ? VisualDensity.compact
                : VisualDensity.standard,
            icon: const Icon(
              Icons.mic_none_rounded,
              color: ConductorColors.sage,
            ),
          ),
          Expanded(
            child: TextField(
              controller: controller,
              enabled: enabled,
              minLines: 1,
              maxLines: 4,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => onSend(),
              decoration: InputDecoration(
                hintText: copy.composerHint,
                hintMaxLines: 1,
                border: InputBorder.none,
                hintStyle: const TextStyle(color: ConductorColors.muted),
              ),
            ),
          ),
          const SizedBox(width: 6),
          FilledButton(
            onPressed: enabled ? onSend : null,
            style: FilledButton.styleFrom(
              backgroundColor: ConductorColors.sage,
              foregroundColor: Colors.white,
              shape: const CircleBorder(),
              padding: const EdgeInsets.all(14),
            ),
            child: const Icon(Icons.arrow_upward_rounded, size: 20),
          ),
        ],
      ),
    );
  }
}
