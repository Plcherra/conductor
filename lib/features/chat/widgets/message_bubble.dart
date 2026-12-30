import "package:material_ui/material_ui.dart";

import "../../../core/copy.dart";
import "../../../core/theme.dart";
import "../../../models/chat_message.dart";
import "../../../features/tasks/task_actions.dart";
import "assistant_orb.dart";
import "english_script_card.dart";

class MessageBubble extends StatelessWidget {
  const MessageBubble({
    super.key,
    required this.message,
    required this.copy,
    required this.language,
  });

  final ChatMessage message;
  final UiCopy copy;
  final String language;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, (1 - value) * 16),
            child: child,
          ),
        );
      },
      child: message.isUser ? _userBubble() : _assistantCard(),
    );
  }

  Widget _userBubble() {
    return Align(
      alignment: Alignment.centerRight,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Container(
          margin: const EdgeInsets.only(bottom: 14, left: 48),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: const BoxDecoration(
            color: ElpisColors.userBubble,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
              bottomLeft: Radius.circular(20),
              bottomRight: Radius.circular(6),
            ),
          ),
          child: Text(
            message.text,
            style: const TextStyle(
              color: Colors.white,
              height: 1.4,
              fontSize: 15.5,
            ),
          ),
        ),
      ),
    );
  }

  Widget _assistantCard() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16, right: 28),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 4),
            child: AssistantOrb(size: 32),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              decoration: BoxDecoration(
                color: ElpisColors.paper,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: ElpisColors.line),
                boxShadow: [
                  BoxShadow(
                    color: ElpisColors.deep.withValues(alpha: 0.04),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    message.text,
                    style: const TextStyle(
                      height: 1.5,
                      fontSize: 15.5,
                      color: ElpisColors.ink,
                    ),
                  ),
                  if (message.nextSteps.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    Text(
                      copy.nextSteps,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: ElpisColors.sage,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...message.nextSteps.asMap().entries.map((entry) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "${entry.key + 1}.",
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                color: ElpisColors.clay,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                entry.value,
                                style: const TextStyle(height: 1.4),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                  if (message.englishScript != null &&
                      message.englishScript!.trim().isNotEmpty)
                    EnglishScriptCard(
                      script: message.englishScript!,
                      copy: copy,
                    ),
                  if (message.intent != null)
                    TaskActions(
                      language: language,
                      intent: message.intent!,
                      englishScript: message.englishScript,
                      stateCode: message.state,
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
