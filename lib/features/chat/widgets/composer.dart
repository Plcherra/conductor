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
    this.listening = false,
  });

  final TextEditingController controller;
  final UiCopy copy;
  final bool enabled;
  final VoidCallback onSend;
  final VoidCallback onVoice;
  final bool listening;

  @override
  Widget build(BuildContext context) {
    ElpisColors.depend(context);
    final narrow = MediaQuery.sizeOf(context).width < 380;
    return Container(
      padding: EdgeInsets.fromLTRB(narrow ? 4 : 8, 6, narrow ? 6 : 8, 6),
      decoration: BoxDecoration(
        color: ElpisColors.paper,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: ElpisColors.line),
      ),
      child: Row(
        children: [
          IconButton(
            tooltip: MediaQuery.sizeOf(context).width < 980
                ? null
                : (listening ? copy.voiceStop : copy.voice),
            onPressed: onVoice,
            visualDensity: narrow
                ? VisualDensity.compact
                : VisualDensity.standard,
            icon: Icon(
              listening ? Icons.mic_rounded : Icons.mic_none_rounded,
              color: listening ? ElpisColors.sage : ElpisColors.muted,
            ),
          ),
          Expanded(
            child: TextField(
              controller: controller,
              enabled: enabled,
              minLines: 1,
              maxLines: 4,
              maxLength: 4000,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => onSend(),
              decoration: InputDecoration(
                hintText: copy.composerHint,
                hintMaxLines: 1,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                filled: false,
                counterText: "",
                hintStyle: TextStyle(color: ElpisColors.muted),
              ),
            ),
          ),
          const SizedBox(width: 6),
          FilledButton(
            onPressed: enabled ? onSend : null,
            style: FilledButton.styleFrom(
              backgroundColor: ElpisColors.sage,
              foregroundColor: ElpisColors.ivory,
              shape: const CircleBorder(),
              minimumSize: const Size(44, 44),
              padding: const EdgeInsets.all(12),
            ),
            child: const Icon(Icons.arrow_upward_rounded, size: 20),
          ),
        ],
      ),
    );
  }
}
