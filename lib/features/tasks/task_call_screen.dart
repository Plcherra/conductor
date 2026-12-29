import "package:flutter/services.dart";
import "package:material_ui/material_ui.dart";

import "../../core/theme.dart";
import "../rmv/link_opener.dart";
import "task_copy.dart";

class TaskCallScreen extends StatefulWidget {
  const TaskCallScreen({
    super.key,
    required this.language,
    required this.title,
    required this.intro,
    required this.agencyLabel,
    required this.englishScript,
    required this.practiceTurns,
    this.phoneDisplay,
    this.telDigits,
    this.officialUrl,
  });

  final String language;
  final String title;
  final String intro;
  final String agencyLabel;
  final String englishScript;
  final List<String> practiceTurns;
  final String? phoneDisplay;
  final String? telDigits;
  final String? officialUrl;

  @override
  State<TaskCallScreen> createState() => _TaskCallScreenState();
}

class _TaskCallScreenState extends State<TaskCallScreen> {
  bool _practicing = false;
  int _step = 0;

  TaskCopy get copy => TaskCopy.of(widget.language);

  Future<void> _dial() async {
    final target = widget.telDigits != null
        ? "tel:${widget.telDigits}"
        : widget.officialUrl;
    if (target == null) return;
    final opened = await const LinkOpener().open(target);
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "${copy.cannotOpen} ${widget.phoneDisplay ?? widget.officialUrl ?? ""}",
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ConductorColors.ivory,
      appBar: AppBar(
        title: Text(_practicing ? copy.practiceTitle : widget.title),
      ),
      body: _practicing ? _practice() : _overview(),
    );
  }

  Widget _overview() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      children: [
        Text(widget.intro, style: const TextStyle(height: 1.45, fontSize: 16)),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: ConductorColors.paper,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: ConductorColors.line),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.agencyLabel,
                style: const TextStyle(color: ConductorColors.muted),
              ),
              const SizedBox(height: 4),
              Text(
                widget.phoneDisplay ?? copy.noPhone,
                style: TextStyle(
                  fontFamily: widget.phoneDisplay == null ? null : "Fraunces",
                  fontSize: widget.phoneDisplay == null ? 16 : 32,
                  color: ConductorColors.deep,
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 12),
              Text(widget.englishScript, style: const TextStyle(height: 1.45)),
            ],
          ),
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: _dial,
          icon: Icon(widget.telDigits == null ? Icons.open_in_new : Icons.call),
          label: Text(
            widget.telDigits == null ? copy.openOfficial : copy.dialNow,
          ),
          style: FilledButton.styleFrom(
            backgroundColor: ConductorColors.sage,
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () => setState(() => _practicing = true),
          icon: const Icon(Icons.record_voice_over_outlined),
          label: Text(copy.practice),
        ),
        if (widget.phoneDisplay != null)
          TextButton(
            onPressed: () async {
              await Clipboard.setData(
                ClipboardData(text: widget.phoneDisplay!),
              );
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(copy.numberCopied),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              }
            },
            child: Text(copy.copyNumber),
          ),
      ],
    );
  }

  Widget _practice() {
    final turns = [
      widget.practiceTurns.first,
      widget.englishScript,
      ...widget.practiceTurns.skip(1),
    ];
    final done = _step >= turns.length;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (done)
            Expanded(
              child: Center(
                child: Text(
                  copy.practiceDone,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 18, height: 1.4),
                ),
              ),
            )
          else ...[
            Text(
              _step.isEven ? copy.theySay : copy.youSay,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: _step.isEven
                    ? ConductorColors.sage
                    : ConductorColors.clay,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              constraints: const BoxConstraints(minHeight: 160),
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: ConductorColors.paper,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: ConductorColors.line),
              ),
              child: Text(
                turns[_step],
                style: const TextStyle(fontSize: 20, height: 1.4),
              ),
            ),
            const Spacer(),
          ],
          const SizedBox(height: 16),
          FilledButton(
            onPressed: done ? _dial : () => setState(() => _step += 1),
            style: FilledButton.styleFrom(
              backgroundColor: ConductorColors.sage,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            child: Text(
              done
                  ? (widget.telDigits == null
                        ? copy.openOfficial
                        : copy.dialNow)
                  : copy.nextLine,
            ),
          ),
        ],
      ),
    );
  }
}
