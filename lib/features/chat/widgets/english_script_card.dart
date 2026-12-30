import "package:flutter/services.dart";
import "package:material_ui/material_ui.dart";

import "../../../core/copy.dart";
import "../../../core/theme.dart";

class EnglishScriptCard extends StatelessWidget {
  const EnglishScriptCard({
    super.key,
    required this.script,
    required this.copy,
  });

  final String script;
  final UiCopy copy;

  @override
  Widget build(BuildContext context) {
    ElpisColors.depend(context);
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: ElpisColors.ivory,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: ElpisColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            children: [
              Icon(
                Icons.record_voice_over_outlined,
                size: 18,
                color: ElpisColors.ink,
              ),
              Text(
                copy.englishScript,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: ElpisColors.ink,
                ),
              ),
              TextButton(
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                ),
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: script));
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(copy.copied),
                        behavior: SnackBarBehavior.floating,
                        margin: const EdgeInsets.fromLTRB(16, 0, 16, 108),
                      ),
                    );
                  }
                },
                child: Text(copy.copyScript),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            script,
            style: TextStyle(height: 1.45, color: ElpisColors.ink),
          ),
        ],
      ),
    );
  }
}
