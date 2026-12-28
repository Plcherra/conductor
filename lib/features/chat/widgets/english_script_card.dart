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
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF3EBE0),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            children: [
              const Icon(
                Icons.record_voice_over_outlined,
                size: 18,
                color: ConductorColors.deep,
              ),
              Text(
                copy.englishScript,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: ConductorColors.deep,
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
            style: const TextStyle(height: 1.45, color: ConductorColors.ink),
          ),
        ],
      ),
    );
  }
}
