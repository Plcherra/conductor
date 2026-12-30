import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:material_ui/material_ui.dart";

import "../../../core/copy.dart";
import "../../../core/theme.dart";
import "../../../features/guide/legal_disclaimer.dart";
import "../../../features/letter/letter_scan_screen.dart";
import "../../../l10n/strings.dart";
import "../../../state/chat_controller.dart";
import "assistant_orb.dart";
import "message_bubble.dart";
import "typing_indicator.dart";

class ConversationBody extends ConsumerWidget {
  const ConversationBody({
    super.key,
    required this.copy,
    required this.language,
    required this.scroll,
    required this.onSuggestion,
  });

  final UiCopy copy;
  final String language;
  final ScrollController scroll;
  final Future<void> Function(String text) onSuggestion;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ElpisColors.depend(context);
    final state = ref.watch(chatControllerProvider);

    if (!state.ready) {
      return Center(
        child: CircularProgressIndicator(color: ElpisColors.sage),
      );
    }

    if (state.messages.isEmpty && !state.isSending) {
      final narrow = MediaQuery.sizeOf(context).width < 430;
      return ListView(
        padding: EdgeInsets.fromLTRB(24, narrow ? 8 : 24, 24, 36),
        children: [
          SizedBox(height: narrow ? 4 : 24),
          Center(child: AssistantOrb(size: narrow ? 56 : 80)),
          SizedBox(height: narrow ? 10 : 22),
          Text(
            copy.emptyTitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: "Inter",
              fontSize: narrow ? 26 : 28,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.4,
              color: ElpisColors.deep,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            copy.emptyBody,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: ElpisColors.muted,
              height: 1.5,
              fontSize: 16,
            ),
          ),
          SizedBox(height: narrow ? 12 : 28),
          LegalDisclaimer(language: language, compact: true),
          SizedBox(height: narrow ? 12 : 20),
          OutlinedButton.icon(
            onPressed: () => openLetterScan(context, inShell: true),
            icon: const Icon(Icons.document_scanner_outlined),
            label: Text(l10nFor(language).letterTitle),
          ),
          SizedBox(height: narrow ? 12 : 20),
          Text(
            copy.tryExample,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: ElpisColors.sage,
            ),
          ),
          const SizedBox(height: 12),
          for (final text in state.suggestions) ...[
            _ExampleButton(text: text, onTap: () => onSuggestion(text)),
            const SizedBox(height: 8),
          ],
        ],
      );
    }

    return ListView.builder(
      key: const Key("conversation-list"),
      controller: scroll,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      itemCount: state.messages.length + (state.isSending ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == state.messages.length) {
          return Padding(
            padding: const EdgeInsets.only(top: 4, bottom: 12),
            child: TypingIndicator(label: copy.thinking),
          );
        }
        final message = state.messages[index];
        return MessageBubble(
          message: message,
          copy: copy,
          language: language,
        );
      },
    );
  }
}

class _ExampleButton extends StatelessWidget {
  const _ExampleButton({required this.text, required this.onTap});

  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    ElpisColors.depend(context);
    return Material(
      color: ElpisColors.paper,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: ElpisColors.line),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Text(text, style: const TextStyle(height: 1.35)),
        ),
      ),
    );
  }
}
