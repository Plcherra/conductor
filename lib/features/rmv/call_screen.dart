import "package:flutter/services.dart";
import "package:material_ui/material_ui.dart";

import "../../core/theme.dart";
import "link_opener.dart";
import "rmv_copy.dart";
import "rmv_directory.dart";

class CallScreen extends StatefulWidget {
  const CallScreen({
    super.key,
    required this.language,
    required this.englishScript,
  });

  final String language;
  final String englishScript;

  @override
  State<CallScreen> createState() => _CallScreenState();
}

class _CallScreenState extends State<CallScreen> {
  bool _practicing = false;
  int _step = 0;

  RmvCopy get copy => RmvCopy.of(widget.language);

  List<_Turn> get _turns {
    const nameHint = "[your name]";
    return [
      const _Turn(
        fromRmv: true,
        text: "Massachusetts RMV, how can I help you?",
      ),
      _Turn(fromRmv: false, text: widget.englishScript),
      const _Turn(fromRmv: true, text: "Can I have your full name, please?"),
      _Turn(fromRmv: false, text: "My name is $nameHint."),
      const _Turn(
        fromRmv: true,
        text:
            "Are you calling to renew a license or to schedule an appointment?",
      ),
      const _Turn(
        fromRmv: false,
        text: "I would like to renew my driver's license. Can you tell me if I can do it online?",
      ),
      const _Turn(
        fromRmv: true,
        text: "You can start at mass.gov/myRMV. If you need an appointment, I can help with that.",
      ),
      const _Turn(
        fromRmv: false,
        text: "Thank you. I will check the website now.",
      ),
    ];
  }

  Future<void> _dial() async {
    final opened = await const LinkOpener().open(RmvDirectory.telUri());
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "${copy.cannotOpen} ${RmvDirectory.contactCenterDisplay}",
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
        title: Text(_practicing ? copy.practiceTitle : copy.callTitle),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (_practicing) {
              setState(() {
                _practicing = false;
                _step = 0;
              });
            } else {
              Navigator.of(context).pop();
            }
          },
        ),
      ),
      body: _practicing ? _practice() : _overview(),
    );
  }

  Widget _overview() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      children: [
        Text(
          copy.callIntro,
          style: const TextStyle(height: 1.45, fontSize: 16),
        ),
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
              const Text(
                "RMV Contact Center",
                style: TextStyle(color: ConductorColors.muted),
              ),
              const SizedBox(height: 4),
              const Text(
                RmvDirectory.contactCenterDisplay,
                style: TextStyle(
                  fontFamily: "Fraunces",
                  fontSize: 32,
                  color: ConductorColors.deep,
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
          icon: const Icon(Icons.call),
          label: Text(copy.dialNow),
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
        TextButton(
          onPressed: () async {
            await Clipboard.setData(
              const ClipboardData(text: RmvDirectory.contactCenterDisplay),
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
    final done = _step >= _turns.length;
    final turn = done ? null : _turns[_step];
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
              turn!.fromRmv ? copy.rmvSays : copy.youSay,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: turn.fromRmv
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
                turn.text,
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
            child: Text(done ? copy.dialNow : copy.nextLine),
          ),
        ],
      ),
    );
  }
}

class _Turn {
  const _Turn({required this.fromRmv, required this.text});

  final bool fromRmv;
  final String text;
}
