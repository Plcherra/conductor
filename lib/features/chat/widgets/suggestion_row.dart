import "package:material_ui/material_ui.dart";

import "../../../core/theme.dart";

class SuggestionRow extends StatelessWidget {
  const SuggestionRow({
    super.key,
    required this.suggestions,
    required this.onTap,
  });

  final List<String> suggestions;
  final Future<void> Function(String text)? onTap;

  @override
  Widget build(BuildContext context) {
    ElpisColors.depend(context);
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final text in suggestions)
          ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.sizeOf(context).width - 48,
            ),
            child: ActionChip(
              label: Text(
                text,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              onPressed: onTap == null ? null : () => onTap!(text),
              backgroundColor: ElpisColors.paper,
              side: BorderSide(color: ElpisColors.line),
            ),
          ),
      ],
    );
  }
}
