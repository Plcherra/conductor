import "package:flutter/services.dart";
import "package:material_ui/material_ui.dart";

import "../../core/theme.dart";
import "../../models/phone_script.dart";
import "../../services/guide_service.dart";
import "../../services/speech_player.dart";
import "guide_copy.dart";
import "legal_disclaimer.dart";

class PhoneHelperScreen extends StatefulWidget {
  const PhoneHelperScreen({
    super.key,
    required this.language,
    this.initialDescription = "",
    this.guideService = const GuideService(),
    this.speechPlayer,
  });

  final String language;
  final String initialDescription;
  final GuideService guideService;
  final SpeechPlayer? speechPlayer;

  @override
  State<PhoneHelperScreen> createState() => _PhoneHelperScreenState();
}

class _PhoneHelperScreenState extends State<PhoneHelperScreen> {
  late final TextEditingController _description;
  late final SpeechPlayer _speech;
  PhoneScript? _script;
  String? _error;
  bool _loading = false;
  bool _practicing = false;
  int _step = 0;

  GuideCopy get copy => GuideCopy.of(widget.language);

  @override
  void initState() {
    super.initState();
    _description = TextEditingController(text: widget.initialDescription);
    _speech = widget.speechPlayer ?? SpeechPlayer();
    if (_shouldAutoBuild(widget.initialDescription)) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _build());
    }
  }

  @override
  void dispose() {
    _speech.stop();
    _description.dispose();
    super.dispose();
  }

  bool _shouldAutoBuild(String description) {
    final text = description.trim().toLowerCase();
    if (text.isEmpty) return false;
    return text != "prepare the english call." &&
        text != "prepare a ligação em inglês." &&
        text != "prepara la llamada en inglés.";
  }

  Future<void> _build() async {
    final text = _description.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _loading = true;
      _error = null;
      _practicing = false;
      _step = 0;
    });
    try {
      final script = await widget.guideService.buildPhoneScript(
        description: text,
        language: widget.language,
      );
      if (!mounted) return;
      setState(() {
        _script = script;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = copy.scriptFailed;
      });
    }
  }

  Future<void> _play(String english) => _speech.speak(english, language: "en");

  @override
  Widget build(BuildContext context) {
    ElpisColors.depend(context);
    return Scaffold(
      backgroundColor: ElpisColors.ivory,
      appBar: AppBar(
        title: Text(_practicing ? copy.practice : copy.phoneTitle),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (_practicing) {
              _speech.stop();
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
      body: _practicing && _script != null ? _practice() : _overview(),
    );
  }

  Widget _overview() {
    final script = _script;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      children: [
        LegalDisclaimer(language: widget.language),
        const SizedBox(height: 12),
        Text(copy.phoneIntro, style: const TextStyle(height: 1.45, fontSize: 16)),
        const SizedBox(height: 8),
        Text(copy.noLiveCall, style: TextStyle(color: ElpisColors.muted)),
        const SizedBox(height: 16),
        TextField(
          controller: _description,
          minLines: 2,
          maxLines: 4,
          decoration: InputDecoration(
            hintText: copy.phoneHint,
            filled: true,
            fillColor: ElpisColors.paper,
          ),
        ),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: _loading ? null : _build,
          style: FilledButton.styleFrom(backgroundColor: ElpisColors.sage),
          child: Text(copy.buildScript),
        ),
        if (_loading) ...[
          const SizedBox(height: 16),
          Center(child: CircularProgressIndicator(color: ElpisColors.sage)),
          const SizedBox(height: 8),
          Center(child: Text(copy.loadingScript)),
        ],
        if (_error != null) ...[
          const SizedBox(height: 12),
          Text(_error!, style: TextStyle(color: ElpisColors.clay)),
        ],
        if (script != null) ...[
          const SizedBox(height: 20),
          Text(
            script.title,
            style: TextStyle(
              fontFamily: "Inter",
              fontSize: 24,
              color: ElpisColors.deep,
            ),
          ),
          const SizedBox(height: 12),
          _card(
            title: copy.englishScript,
            body: script.englishScript,
            onPlay: () => _play(script.englishScript),
          ),
          if (script.translation.isNotEmpty) ...[
            const SizedBox(height: 10),
            _card(title: copy.translation, body: script.translation),
          ],
          if (script.keyPhrases.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(copy.keyPhrases, style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            ...script.keyPhrases.map(
              (phrase) => _card(
                title: phrase.english,
                body: phrase.translation,
                copyText: phrase.english,
                onPlay: () => _play(phrase.english),
              ),
            ),
          ],
          if (script.likelyQuestions.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(
              copy.likelyQuestions,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            ...script.likelyQuestions.map(
              (item) => _card(
                title: item.question,
                body: [
                  item.answerEnglish,
                  if (item.answerTranslation.isNotEmpty) item.answerTranslation,
                ].join("\n"),
                onPlay: () => _play(item.answerEnglish),
              ),
            ),
          ],
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () => setState(() => _practicing = true),
            icon: const Icon(Icons.record_voice_over_outlined),
            label: Text(copy.practice),
          ),
        ],
      ],
    );
  }

  Widget _practice() {
    final turns = _script!.practiceTurns.isNotEmpty
        ? _script!.practiceTurns
        : [
            PhoneTurn(speaker: "you", english: _script!.englishScript),
          ];
    final done = _step >= turns.length;
    final turn = done ? null : turns[_step];
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: done
                ? Center(
                    child: Text(
                      copy.practiceDone,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 18, height: 1.4),
                    ),
                  )
                : ListView(
                    children: [
                      Text(
                        turn!.fromUser ? copy.youSay : copy.theySay,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: turn.fromUser
                              ? ElpisColors.clay
                              : ElpisColors.sage,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        constraints: const BoxConstraints(minHeight: 140),
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: ElpisColors.paper,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: ElpisColors.line),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              turn.english,
                              style: const TextStyle(fontSize: 20, height: 1.4),
                            ),
                            if (turn.translation.isNotEmpty) ...[
                              const SizedBox(height: 10),
                              Text(
                                turn.translation,
                                style: TextStyle(
                                  color: ElpisColors.muted,
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: () => _play(turn.english),
                        icon: const Icon(Icons.volume_up_outlined),
                        label: Text(copy.playLine),
                      ),
                    ],
                  ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: done
                ? () => setState(() {
                    _practicing = false;
                    _step = 0;
                  })
                : () async {
                    final next = turns[_step];
                    await _play(next.english);
                    if (!mounted) return;
                    setState(() => _step += 1);
                  },
            style: FilledButton.styleFrom(
              backgroundColor: ElpisColors.sage,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            child: Text(done ? copy.phoneTitle : copy.nextLine),
          ),
        ],
      ),
    );
  }

  Widget _card({
    required String title,
    required String body,
    String? copyText,
    VoidCallback? onPlay,
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: ElpisColors.paper,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: ElpisColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              if (onPlay != null)
                IconButton(
                  tooltip: copy.playLine,
                  onPressed: onPlay,
                  icon: const Icon(Icons.volume_up_outlined),
                ),
              IconButton(
                tooltip: copy.englishScript,
                onPressed: () => Clipboard.setData(
                  ClipboardData(text: copyText ?? body),
                ),
                icon: const Icon(Icons.copy_outlined),
              ),
            ],
          ),
          if (body.isNotEmpty) Text(body, style: const TextStyle(height: 1.4)),
        ],
      ),
    );
  }
}
