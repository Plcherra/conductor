import "package:material_ui/material_ui.dart";

import "../../core/theme.dart";
import "../../features/rmv/call_screen.dart";
import "../../features/rmv/form_prep_screen.dart";
import "../../features/rmv/link_opener.dart";
import "../../features/tasks/task_call_screen.dart";
import "../../features/tasks/task_prep_screen.dart";
import "../../l10n/strings.dart";
import "../../services/service_session_store.dart";

class OfficialService {
  const OfficialService({
    required this.id,
    required this.title,
    required this.url,
    required this.kind,
    this.stateCode,
  });

  final String id;
  final String title;
  final String url;
  final String kind;
  final String? stateCode;
}

class ServiceSessionScreen extends StatefulWidget {
  const ServiceSessionScreen({
    super.key,
    required this.language,
    required this.service,
  });

  final String language;
  final OfficialService service;

  @override
  State<ServiceSessionScreen> createState() => _ServiceSessionScreenState();
}

class _ServiceSessionScreenState extends State<ServiceSessionScreen>
    with WidgetsBindingObserver {
  final _store = ServiceSessionStore();
  String _status = ServiceSession.idle;
  bool _ready = false;
  bool _waitingForReturn = false;

  AppLocalizations get _l10n => l10nFor(widget.language);
  bool get _publicTool => widget.service.kind == "uscis";

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _restore();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _waitingForReturn && mounted) {
      setState(() {});
    }
  }

  Future<void> _restore() async {
    final sessions = await _store.load();
    setState(() {
      _status = sessions[widget.service.id]?.status ?? ServiceSession.idle;
      _waitingForReturn = _status == ServiceSession.opened;
      _ready = true;
    });
  }

  Future<void> _setStatus(String status) async {
    await _store.save(widget.service.id, status);
    if (!mounted) return;
    setState(() {
      _status = status;
      _waitingForReturn = status == ServiceSession.opened;
    });
  }

  Future<void> _openOfficial() async {
    if (_status == ServiceSession.idle || _status == ServiceSession.opened) {
      await _setStatus(ServiceSession.opened);
    }
    final opened = await const LinkOpener().open(widget.service.url);
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_l10n.couldNotOpenSite(widget.service.url))),
      );
    }
  }

  Future<void> _continueAfterSignIn() async {
    await _setStatus(ServiceSession.signedIn);
    if (!mounted) return;
    await Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => _prepScreen()));
  }

  Future<void> _helpSigningIn() async {
    await _setStatus(ServiceSession.blocked);
    if (!mounted) return;
    await Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => _callScreen()));
  }

  Future<void> _noAccount() async {
    await _setStatus(ServiceSession.noAccount);
  }

  List<String> _packet(
    AppLocalizations l10n,
    String name,
    String city,
    String detail,
    List<String> extra,
  ) {
    return [
      if (name.isNotEmpty) l10n.packetName(name),
      if (city.isNotEmpty) l10n.packetCity(city),
      if (detail.isNotEmpty) l10n.packetRequest(detail),
      ...extra,
    ];
  }

  Widget _prepScreen() {
    final l10n = _l10n;
    switch (widget.service.kind) {
      case "rmv":
        return FormPrepScreen(language: widget.language);
      case "masshealth":
        return TaskPrepScreen(
          language: widget.language,
          storageKey: "conductor.masshealth",
          title: l10n.prepareMasshealth,
          intro: l10n.masshealthPrepIntro,
          officialUrl: widget.service.url,
          packetSteps: (name, city, detail) => _packet(l10n, name, city, detail, [
            l10n.returnMaLogin,
            l10n.doNotWriteSsnOrPassword,
          ]),
        );
      case "mychart":
        return TaskPrepScreen(
          language: widget.language,
          storageKey: "conductor.mychart",
          title: l10n.prepareMychart,
          intro: l10n.mychartPrepIntroSession,
          officialUrl: widget.service.url,
          packetSteps: (name, city, detail) =>
              _packet(l10n, name, city, detail, [l10n.returnMychart]),
        );
      case "uscis":
        return TaskPrepScreen(
          language: widget.language,
          storageKey: "conductor.uscis",
          title: l10n.prepareUscis,
          intro: l10n.uscisPrepIntro,
          officialUrl: widget.service.url,
          packetSteps: (name, city, detail) => _packet(l10n, name, "", detail, [
            l10n.openCaseStatusPasteReceipt,
            l10n.unclearNoticeBringToElpis,
          ]),
        );
      case "ssa":
        return TaskPrepScreen(
          language: widget.language,
          storageKey: "conductor.ssa",
          title: l10n.prepareSsa,
          intro: l10n.ssaPrepIntro,
          officialUrl: widget.service.url,
          packetSteps: (name, city, detail) => _packet(l10n, name, city, detail, [
            l10n.returnSsa,
            l10n.doNotWriteSsn,
          ]),
        );
      default:
        return TaskPrepScreen(
          language: widget.language,
          storageKey: "conductor.dmv.${widget.service.stateCode ?? "other"}",
          title: l10n.prepareDmv,
          intro: l10n.dmvPrepIntroSession,
          officialUrl: widget.service.url,
          packetSteps: (name, city, detail) =>
              _packet(l10n, name, city, detail, [l10n.returnDmv]),
        );
    }
  }

  Widget _callScreen() {
    final l10n = _l10n;
    if (widget.service.kind == "rmv") {
      return CallScreen(
        language: widget.language,
        englishScript:
            "Hello, my name is [your name]. I could not sign in to myRMV. Can you help me, or tell me how to reset my MyMassGov login? I would also like a Portuguese or Spanish interpreter if one is available. Thank you.",
      );
    }
    return TaskCallScreen(
      language: widget.language,
      title: l10n.askHelpSigningIn,
      intro: l10n.callFromYourPhone,
      agencyLabel: widget.service.title,
      englishScript:
          "Hello, my name is [your name]. I could not sign in to ${widget.service.title}. Can you help me get back into my account? I would also like an interpreter if one is available. Thank you.",
      practiceTurns: const [
        "Thank you for calling. How can I help you?",
        "Can I have your full name, please?",
        "My name is [your name].",
        "Are you calling because you cannot sign in?",
        "Yes. I need help getting back into my account.",
      ],
      officialUrl: widget.service.url,
      phoneDisplay: widget.service.kind == "masshealth"
          ? "800-841-2900"
          : widget.service.kind == "ssa"
          ? "800-772-1213"
          : null,
      telDigits: widget.service.kind == "masshealth"
          ? "8008412900"
          : widget.service.kind == "ssa"
          ? "8007721213"
          : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    ElpisColors.depend(context);
    final l10n = _l10n;
    return Scaffold(
      backgroundColor: ElpisColors.ivory,
      appBar: AppBar(title: Text(widget.service.title)),
      body: !_ready
          ? Center(
              child: CircularProgressIndicator(color: ElpisColors.sage),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
              children: [
                Text(
                  _publicTool ? l10n.uscisPublicIntro : l10n.officialLoginIntro,
                  style: const TextStyle(height: 1.45, fontSize: 16),
                ),
                const SizedBox(height: 16),
                _step(
                  "1",
                  _publicTool
                      ? l10n.openOfficialCaseStatus
                      : l10n.openOfficialLogin,
                ),
                _step(
                  "2",
                  _publicTool ? l10n.pasteReceiptYourself : l10n.signInYourself,
                ),
                _step("3", l10n.comeBackAndTell),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: _openOfficial,
                  style: FilledButton.styleFrom(
                    backgroundColor: ElpisColors.sage,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: Text(
                    _publicTool
                        ? l10n.openOfficialCaseStatusButton
                        : l10n.openOfficialLoginButton,
                  ),
                ),
                const SizedBox(height: 22),
                Text(
                  l10n.whenYouReturnChoose,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: _continueAfterSignIn,
                  style: FilledButton.styleFrom(
                    backgroundColor: ElpisColors.sage,
                  ),
                  child: Text(
                    _publicTool
                        ? l10n.alreadyCheckedStatus
                        : l10n.managedToSignIn,
                  ),
                ),
                const SizedBox(height: 8),
                OutlinedButton(
                  onPressed: _helpSigningIn,
                  child: Text(
                    _publicTool ? l10n.couldNotCheck : l10n.couldNotSignIn,
                  ),
                ),
                if (!_publicTool) ...[
                  const SizedBox(height: 8),
                  OutlinedButton(
                    onPressed: _noAccount,
                    child: Text(l10n.noAccountYet),
                  ),
                ],
                if (_status == ServiceSession.noAccount) ...[
                  const SizedBox(height: 16),
                  Text(
                    _createAccountCopy(l10n),
                    style: const TextStyle(height: 1.45),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: _openOfficial,
                    child: Text(l10n.openOfficialAccountPage),
                  ),
                ],
                if (_status == ServiceSession.signedIn) ...[
                  const SizedBox(height: 16),
                  Text(
                    l10n.signedInRecorded,
                    style: TextStyle(
                      color: ElpisColors.muted,
                      height: 1.4,
                    ),
                  ),
                ],
              ],
            ),
    );
  }

  Widget _step(String number, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "$number.",
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: ElpisColors.sage,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: const TextStyle(height: 1.4))),
        ],
      ),
    );
  }

  String _createAccountCopy(AppLocalizations l10n) {
    if (widget.service.kind == "mychart") return l10n.createMychartAccount;
    if (widget.service.kind == "masshealth") return l10n.createMasshealthAccount;
    if (widget.service.kind == "rmv") return l10n.createRmvAccount;
    if (widget.service.kind == "uscis") return l10n.uscisNoAccountNeeded;
    if (widget.service.kind == "ssa") return l10n.createSsaAccount;
    return l10n.createDmvAccount;
  }
}
