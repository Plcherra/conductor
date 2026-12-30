import "package:material_ui/material_ui.dart";

import "../../core/theme.dart";
import "../../l10n/strings.dart";
import "../rmv/link_opener.dart";
import "../rmv/plate_renewal_screen.dart";
import "../rmv/rmv_actions.dart";
import "state_dmvs.dart";
import "state_picker_screen.dart";
import "task_call_screen.dart";
import "task_copy.dart";
import "task_prep_screen.dart";

class TaskActions extends StatelessWidget {
  const TaskActions({
    super.key,
    required this.language,
    required this.intent,
    this.englishScript,
    this.stateCode,
  });

  final String language;
  final String intent;
  final String? englishScript;
  final String? stateCode;

  @override
  Widget build(BuildContext context) {
    ElpisColors.depend(context);
    final l10n = l10nFor(language);
    if (intent == "plate_renewal") {
      return Padding(
        padding: const EdgeInsets.only(top: 14),
        child: FilledButton(
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => PlateRenewalScreen(language: language),
              ),
            );
          },
          style: FilledButton.styleFrom(backgroundColor: ElpisColors.sage),
          child: Text(l10n.preparePlate),
        ),
      );
    }
    if (intent == "uscis_case") {
      return Padding(
        padding: const EdgeInsets.only(top: 14),
        child: FilledButton(
          onPressed: () => const LinkOpener().open(
            "https://egov.uscis.gov/casestatus/landing.do",
          ),
          style: FilledButton.styleFrom(backgroundColor: ElpisColors.sage),
          child: Text(l10n.openOfficialCaseStatusButton),
        ),
      );
    }
    if (intent == "rmv_renewal" || intent == "rmv_appointment") {
      return RmvActions(
        language: language,
        intent: intent,
        englishScript: englishScript,
      );
    }
    if (intent == "mychart" ||
        intent == "masshealth" ||
        intent == "dmv_other") {
      return _OtherTaskActions(
        language: language,
        intent: intent,
        englishScript: englishScript,
        stateCode: stateCode,
      );
    }
    return const SizedBox.shrink();
  }
}

class _OtherTaskActions extends StatelessWidget {
  const _OtherTaskActions({
    required this.language,
    required this.intent,
    this.englishScript,
    this.stateCode,
  });

  final String language;
  final String intent;
  final String? englishScript;
  final String? stateCode;

  @override
  Widget build(BuildContext context) {
    ElpisColors.depend(context);
    final copy = TaskCopy.of(language);
    final spec = _spec();

    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          FilledButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => TaskPrepScreen(
                    language: language,
                    storageKey: spec.storageKey,
                    title: spec.prepTitle,
                    intro: spec.prepIntro,
                    officialUrl: spec.officialUrl,
                    packetSteps: spec.packetSteps,
                  ),
                ),
              );
            },
            style: FilledButton.styleFrom(
              backgroundColor: ElpisColors.sage,
            ),
            child: Text(copy.prepare),
          ),
          OutlinedButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => TaskCallScreen(
                    language: language,
                    title: spec.callTitle,
                    intro: spec.callIntro,
                    agencyLabel: spec.agencyLabel,
                    englishScript: spec.script,
                    practiceTurns: spec.practiceTurns,
                    phoneDisplay: spec.phoneDisplay,
                    telDigits: spec.telDigits,
                    officialUrl: spec.officialUrl,
                  ),
                ),
              );
            },
            child: Text(copy.call),
          ),
          TextButton(
            onPressed: () async {
              if (intent == "dmv_other" &&
                  StateDmvs.byCode(stateCode) == null) {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => StatePickerScreen(language: language),
                  ),
                );
                return;
              }
              final opened = await const LinkOpener().open(spec.officialUrl);
              if (!opened && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text("${copy.cannotOpen} ${spec.officialUrl}"),
                    behavior: SnackBarBehavior.floating,
                    margin: const EdgeInsets.fromLTRB(16, 0, 16, 108),
                  ),
                );
              }
            },
            child: Text(
              intent == "dmv_other" && StateDmvs.byCode(stateCode) == null
                  ? copy.chooseState
                  : copy.openOfficial,
            ),
          ),
        ],
      ),
    );
  }

  List<String> _basePacket(
    AppLocalizations l10n,
    String name,
    String city,
    String detail,
  ) {
    return [
      if (name.isNotEmpty) l10n.packetName(name),
      if (city.isNotEmpty) l10n.packetCity(city),
      if (detail.isNotEmpty) l10n.packetRequest(detail),
    ];
  }

  _TaskSpec _spec() {
    final l10n = l10nFor(language);
    if (intent == "mychart") {
      return _TaskSpec(
        storageKey: "conductor.mychart",
        prepTitle: l10n.prepareMychart,
        prepIntro: l10n.mychartPrepIntro,
        officialUrl: "https://www.mychart.org/l/en-us/login/",
        packetSteps: (name, city, detail) => [
          ..._basePacket(l10n, name, city, detail),
          l10n.findMychartSearch,
          l10n.signInMychartYourself,
          l10n.mychartNoAccount,
        ],
        callTitle: l10n.callAboutMychart,
        callIntro: l10n.mychartCallIntro,
        agencyLabel: "MyChart help desk",
        script: englishScript?.trim().isNotEmpty == true
            ? englishScript!
            : "Hello, my name is [your name]. I need help with my MyChart account. I would like to [schedule an appointment / see my test results / send a message to my doctor]. Can you help me, or tell me the MyChart website for this clinic? Thank you.",
        practiceTurns: const [
          "Thank you for calling. How can I help you?",
          "Can I have your full name, please?",
          "My name is [your name].",
          "Are you calling about MyChart or a medical appointment?",
          "I need help with MyChart. I can log in myself if you tell me the correct website.",
        ],
      );
    }

    if (intent == "masshealth") {
      return _TaskSpec(
        storageKey: "conductor.masshealth",
        prepTitle: l10n.prepareMasshealth,
        prepIntro: l10n.masshealthPrepIntroTask,
        officialUrl:
            "https://www.mass.gov/how-to/apply-for-masshealth-the-health-safety-net-or-the-childrens-medical-security-plan",
        packetSteps: (name, city, detail) => [
          ..._basePacket(l10n, name, city, detail),
          l10n.masshealthHaveReady,
          l10n.masshealthMaLogin,
          l10n.masshealthSsnOfficial,
          l10n.masshealthCallAlso,
        ],
        callTitle: l10n.callMasshealth,
        callIntro: l10n.masshealthCallIntro,
        agencyLabel: "MassHealth Customer Service",
        script: englishScript?.trim().isNotEmpty == true
            ? englishScript!
            : "Hello, my name is [your name]. I need help with MassHealth. I would like to [apply / renew my coverage / replace my card]. I live in [city], Massachusetts. I would also like a Portuguese or Spanish interpreter if one is available. Thank you.",
        practiceTurns: const [
          "MassHealth, how can I help you?",
          "Can I have your full name, please?",
          "My name is [your name].",
          "Are you calling to apply, renew, or ask about a card?",
          "I need help with my MassHealth coverage. I would also like an interpreter.",
        ],
        phoneDisplay: "800-841-2900",
        telDigits: "8008412900",
      );
    }

    final state = StateDmvs.byCode(stateCode);
    final stateName = state?.name ?? l10n.yourState;
    final agency = state?.agency ?? l10n.stateDmv;
    final url = state?.url ?? StateDmvs.usaGovDirectory;
    return _TaskSpec(
      storageKey: "conductor.dmv.${state?.code ?? "other"}",
      prepTitle: l10n.prepareDmv,
      prepIntro: l10n.dmvPrepIntroTask(stateName),
      officialUrl: url,
      packetSteps: (name, city, detail) => [
        if (name.isNotEmpty) l10n.packetName(name),
        if (city.isNotEmpty) l10n.packetCity(city),
        l10n.packetState(stateName),
        if (detail.isNotEmpty) l10n.packetRequest(detail),
        l10n.openAgencySite(agency),
        l10n.dmvSignInYourself,
        l10n.dmvConfirmOnline,
      ],
      callTitle: l10n.callDmv,
      callIntro: l10n.dmvCallIntro,
      agencyLabel: agency,
      script: englishScript?.trim().isNotEmpty == true
          ? englishScript!
          : "Hello, my name is [your name]. I would like to renew my driver's license in $stateName. Can you tell me if I can renew online, or if I need an appointment? Thank you.",
      practiceTurns: [
        "$agency, how can I help you?",
        "Can I have your full name, please?",
        "My name is [your name].",
        "Are you calling to renew a license or to schedule an appointment?",
        "I would like to renew my driver's license. Can I do it online?",
      ],
    );
  }
}

class _TaskSpec {
  const _TaskSpec({
    required this.storageKey,
    required this.prepTitle,
    required this.prepIntro,
    required this.officialUrl,
    required this.packetSteps,
    required this.callTitle,
    required this.callIntro,
    required this.agencyLabel,
    required this.script,
    required this.practiceTurns,
    this.phoneDisplay,
    this.telDigits,
  });

  final String storageKey;
  final String prepTitle;
  final String prepIntro;
  final String officialUrl;
  final List<String> Function(String name, String city, String detail)
  packetSteps;
  final String callTitle;
  final String callIntro;
  final String agencyLabel;
  final String script;
  final List<String> practiceTurns;
  final String? phoneDisplay;
  final String? telDigits;
}
