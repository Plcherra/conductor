import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:material_ui/material_ui.dart";

import "../../core/locale_formats.dart";
import "../../core/theme.dart";
import "../../l10n/strings.dart";
import "../../models/letter_explanation.dart";
import "../../services/elpis_supabase.dart";
import "../../services/letter_scan_service.dart";
import "../../state/chat_controller.dart";
import "../../state/profile_controller.dart";
import "../../state/shell_controller.dart";
import "../chat/widgets/ambient_background.dart";

final letterScanServiceProvider = Provider<LetterScanService>(
  (ref) => LetterScanService(),
);

class LetterScanScreen extends ConsumerStatefulWidget {
  const LetterScanScreen({super.key, this.inShell = false});

  final bool inShell;

  @override
  ConsumerState<LetterScanScreen> createState() => _LetterScanScreenState();
}

class _LetterScanScreenState extends ConsumerState<LetterScanScreen> {
  bool _working = false;
  String? _error;
  LetterExplanation? _result;

  Future<void> _run(Future<PickedLetter?> Function() pick) async {
    final l10n = l10nFor(ref.read(profileControllerProvider).profile.language);
    if (!ElpisSupabase.ready) {
      setState(() => _error = l10n.letterNeedSignIn);
      return;
    }
    setState(() {
      _working = true;
      _error = null;
    });
    try {
      final picked = await pick();
      if (picked == null) {
        setState(() => _working = false);
        return;
      }
      final explanation = await ref
          .read(letterScanServiceProvider)
          .explain(picked);
      if (!mounted) return;
      setState(() {
        _result = explanation;
        _working = false;
      });
    } on LetterScanFailure catch (failure) {
      if (!mounted) return;
      setState(() {
        _working = false;
        _error = _errorText(l10n, failure.code);
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _working = false;
        _error = l10n.letterFailed;
      });
    }
  }

  Future<void> _ask(String question) async {
    final result = _result;
    if (result == null) return;
    final language = ref.read(profileControllerProvider).profile.language;
    final l10n = l10nFor(language);
    final lead = l10n.letterFollowUpLead;
    final budget = (4000 - lead.length - question.length - 4).clamp(200, 3600);
    final prompt =
        "$lead\n${result.summaryForChat(maxLength: budget)}\n\n$question";
    final chat = ref.read(chatControllerProvider.notifier);
    final tabs = ref.read(shellTabProvider.notifier);
    final navigator = Navigator.of(context);
    await chat.startNewChat();
    if (widget.inShell) {
      navigator.pop();
      tabs.open(ShellTabController.chat);
    } else {
      navigator.popUntil((route) => route.isFirst);
    }
    await chat.send(prompt);
  }

  @override
  Widget build(BuildContext context) {
    ElpisColors.depend(context);
    final language = ref.watch(profileControllerProvider).profile.language;
    final l10n = l10nFor(language);
    final service = ref.watch(letterScanServiceProvider);

    return Scaffold(
      body: AmbientBackground(
        child: SafeArea(
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                children: [
                  Row(
                    children: [
                      IconButton(
                        tooltip: l10n.back,
                        onPressed: () => Navigator.of(context).maybePop(),
                        icon: const Icon(Icons.arrow_back),
                      ),
                      Expanded(
                        child: Text(
                          l10n.letterTitle,
                          style: TextStyle(
                            fontFamily: "Inter",
                            fontSize: 26,
                            fontWeight: FontWeight.w600,
                            color: ElpisColors.deep,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.letterBody,
                    style: TextStyle(color: ElpisColors.muted, height: 1.45),
                  ),
                  const SizedBox(height: 16),
                  if (_result == null) ...[
                    FilledButton.icon(
                      onPressed: _working
                          ? null
                          : () => _run(service.takePhoto),
                      icon: const Icon(Icons.photo_camera_outlined),
                      label: Text(l10n.letterTakePhoto),
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      onPressed: _working
                          ? null
                          : () => _run(service.pickImage),
                      icon: const Icon(Icons.image_outlined),
                      label: Text(l10n.letterChoosePhoto),
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      onPressed: _working ? null : () => _run(service.pickPdf),
                      icon: const Icon(Icons.picture_as_pdf_outlined),
                      label: Text(l10n.letterUploadPdf),
                    ),
                  ],
                  if (_working) ...[
                    const SizedBox(height: 24),
                    Center(
                      child: CircularProgressIndicator(color: ElpisColors.sage),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      l10n.letterWorking,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: ElpisColors.muted),
                    ),
                  ],
                  if (_error != null) ...[
                    const SizedBox(height: 16),
                    Text(_error!, style: TextStyle(color: ElpisColors.clay)),
                  ],
                  if (_result != null) ...[
                    const SizedBox(height: 8),
                    _ResultCard(result: _result!, language: language),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () => _ask(l10n.letterAskWhatToDo),
                      child: Text(l10n.letterAskWhatToDo),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton(
                      onPressed: () => _ask(l10n.letterAskDeadline),
                      child: Text(l10n.letterAskDeadline),
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: () {
                        setState(() {
                          _result = null;
                          _error = null;
                        });
                      },
                      child: Text(l10n.letterScanAnother),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({required this.result, required this.language});

  final LetterExplanation result;
  final String language;

  @override
  Widget build(BuildContext context) {
    ElpisColors.depend(context);
    final l10n = l10nFor(language);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _section(l10n.letterWhatItIs, result.whatItIs),
        _section(l10n.letterWhoSent, result.whoSentIt),
        _section(l10n.letterWhatItAsks, result.whatItAsks),
        _heading(l10n.letterDeadlines),
        if (result.deadlines.isEmpty)
          Text(
            l10n.letterNoDeadlines,
            style: TextStyle(color: ElpisColors.muted),
          )
        else
          for (final deadline in result.deadlines)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: ElpisColors.glow.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (deadline.date != null)
                        Text(
                          _formatDate(deadline.date!, language),
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: ElpisColors.sage,
                            fontSize: 16,
                          ),
                        ),
                      Text(deadline.label, style: const TextStyle(height: 1.4)),
                    ],
                  ),
                ),
              ),
            ),
        const SizedBox(height: 12),
        _heading(l10n.letterAmounts),
        if (result.amounts.isEmpty)
          Text(l10n.letterNoAmounts, style: TextStyle(color: ElpisColors.muted))
        else
          for (final amount in result.amounts)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text("${amount.label}: ${amount.amount}"),
            ),
        const SizedBox(height: 12),
        _heading(l10n.letterNextSteps),
        for (final step in result.nextSteps)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("•  "),
                Expanded(
                  child: Text(step, style: const TextStyle(height: 1.4)),
                ),
              ],
            ),
          ),
        const SizedBox(height: 12),
        Text(
          result.caution.isEmpty ? l10n.letterCaution : result.caution,
          style: TextStyle(color: ElpisColors.clay, height: 1.4),
        ),
        const SizedBox(height: 6),
        Text(
          l10n.letterCaution,
          style: TextStyle(color: ElpisColors.muted, height: 1.4, fontSize: 13),
        ),
      ],
    );
  }

  Widget _heading(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: TextStyle(fontWeight: FontWeight.w700, color: ElpisColors.sage),
      ),
    );
  }

  Widget _section(String title, String body) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _heading(title),
          Text(body, style: const TextStyle(height: 1.45, fontSize: 16)),
        ],
      ),
    );
  }

  String _formatDate(String iso, String language) {
    final parsed = DateTime.tryParse(iso);
    if (parsed == null) return iso;
    return LocaleFormats.date(parsed, language);
  }
}

String _errorText(AppLocalizations l10n, String code) {
  switch (code) {
    case "rate_limited":
      return l10n.letterRateLimited;
    case "file_too_large":
      return l10n.letterTooLarge;
    case "unsupported_type":
    case "invalid_path":
      return l10n.letterUnsupported;
    case "unauthorized":
      return l10n.letterNeedSignIn;
    case "letter_unavailable":
      return l10n.letterUnavailable;
    default:
      return l10n.letterFailed;
  }
}

Future<void> openLetterScan(BuildContext context, {bool inShell = false}) {
  return Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => LetterScanScreen(inShell: inShell)),
  );
}
