import "package:material_ui/material_ui.dart";

import "../../core/theme.dart";
import "../rmv/link_opener.dart";
import "guide_copy.dart";

class LegalDisclaimer extends StatelessWidget {
  const LegalDisclaimer({
    super.key,
    required this.language,
    this.immigration = false,
    this.compact = false,
  });

  final String language;
  final bool immigration;
  final bool compact;

  static const legalHelpUrl =
      "https://www.uscis.gov/avoid-scams/find-legal-services";
  static const accreditedUrl =
      "https://www.justice.gov/eoir/recognition-accreditation-roster-reports";

  @override
  Widget build(BuildContext context) {
    ElpisColors.depend(context);
    final copy = GuideCopy.of(language);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: ElpisColors.paper,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: ElpisColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            compact ? copy.disclaimerShort : copy.disclaimer,
            style: const TextStyle(height: 1.4),
          ),
          if (immigration) ...[
            const SizedBox(height: 8),
            Text(copy.immigrationHelp, style: const TextStyle(height: 1.4)),
            const SizedBox(height: 4),
            Wrap(
              spacing: 8,
              children: [
                TextButton(
                  onPressed: () => const LinkOpener().open(legalHelpUrl),
                  child: Text(copy.findLegalHelp),
                ),
                TextButton(
                  onPressed: () => const LinkOpener().open(accreditedUrl),
                  child: Text(copy.accreditedRoster),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
