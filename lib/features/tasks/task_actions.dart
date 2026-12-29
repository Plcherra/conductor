import "package:material_ui/material_ui.dart";

import "../../core/theme.dart";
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
          style: FilledButton.styleFrom(backgroundColor: ConductorColors.sage),
          child: Text(
            language == "es" ? "Preparar la placa" : "Preparar a placa",
          ),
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
          style: FilledButton.styleFrom(backgroundColor: ConductorColors.sage),
          child: Text(
            language == "es"
                ? "Abrir Case Status oficial"
                : "Abrir Case Status oficial",
          ),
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
              backgroundColor: ConductorColors.sage,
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

  _TaskSpec _spec() {
    final es = language == "es";
    if (intent == "mychart") {
      return _TaskSpec(
        storageKey: "conductor.mychart",
        prepTitle: es ? "Preparar MyChart" : "Preparar o MyChart",
        prepIntro: es
            ? "MyChart es el portal de cada hospital o clínica. Anota el nombre de la organización y lo que necesitas. Tú entras y envías."
            : "O MyChart é o portal de cada hospital ou clínica. Anote o nome da organização e o que você precisa. Você entra e envia.",
        officialUrl: "https://www.mychart.org/l/en-us/login/",
        packetSteps: (name, city, detail) => es
            ? [
                if (name.isNotEmpty) "Nombre: $name",
                if (city.isNotEmpty) "Ciudad: $city",
                if (detail.isNotEmpty) "Pedido: $detail",
                "Abre Find your MyChart y busca tu hospital o clínica.",
                "Entra tú mismo con tu usuario. Conductor no pide la contraseña.",
                "Si no tienes cuenta, usa el código de activación o Sign up en el sitio de tu organización.",
              ]
            : [
                if (name.isNotEmpty) "Nome: $name",
                if (city.isNotEmpty) "Cidade: $city",
                if (detail.isNotEmpty) "Pedido: $detail",
                "Abra Find your MyChart e busque seu hospital ou clínica.",
                "Entre você mesmo com o seu usuário. O Conductor não pede a senha.",
                "Se ainda não tem conta, use o código de ativação ou Sign up no site da sua organização.",
              ],
        callTitle: es ? "Llamar por MyChart" : "Ligar sobre o MyChart",
        callIntro: es
            ? "Cada hospital tiene su propio teléfono de MyChart. Usa el número de tu tarjeta o del sitio de la clínica. La llamada sale de tu teléfono."
            : "Cada hospital tem o próprio telefone do MyChart. Use o número do seu cartão ou do site da clínica. A ligação sai do seu telefone.",
        agencyLabel: "MyChart help desk",
        script: englishScript?.trim().isNotEmpty == true ? englishScript! : "Hello, my name is [your name]. I need help with my MyChart account. I would like to [schedule an appointment / see my test results / send a message to my doctor]. Can you help me, or tell me the MyChart website for this clinic? Thank you.",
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
        prepTitle: es ? "Preparar MassHealth" : "Preparar o MassHealth",
        prepIntro: es
            ? "MassHealth es el seguro de salud de Massachusetts. Prepara lo que vas a necesitar. Tú creas la cuenta, entras y envías."
            : "O MassHealth é o seguro de saúde de Massachusetts. Prepare o que você vai precisar. Você cria a conta, entra e envia.",
        officialUrl: "https://www.mass.gov/how-to/apply-for-masshealth-the-health-safety-net-or-the-childrens-medical-security-plan",
        packetSteps: (name, city, detail) => es
            ? [
                if (name.isNotEmpty) "Nombre: $name",
                if (city.isNotEmpty) "Ciudad: $city",
                if (detail.isNotEmpty) "Pedido: $detail",
                "Ten a mano ingresos, seguro actual e información del hogar.",
                "Si tienes menos de 65 años, la vía más rápida es una cuenta MA Login en mahix.org.",
                "Escribe el SSN y los documentos solo en el sitio oficial. No los guardes en Conductor.",
                "También puedes llamar al 800-841-2900. Hay intérprete.",
              ]
            : [
                if (name.isNotEmpty) "Nome: $name",
                if (city.isNotEmpty) "Cidade: $city",
                if (detail.isNotEmpty) "Pedido: $detail",
                "Tenha em mãos renda, seguro atual e informações da casa.",
                "Se você tem menos de 65 anos, o caminho mais rápido é uma conta MA Login em mahix.org.",
                "Digite o SSN e os documentos só no site oficial. Não guarde isso no Conductor.",
                "Você também pode ligar para 800-841-2900. Há intérprete.",
              ],
        callTitle: es ? "Llamar a MassHealth" : "Ligar para o MassHealth",
        callIntro: es
            ? "La llamada sale de tu teléfono al centro oficial de MassHealth. Conductor no habla por ti."
            : "A ligação sai do seu telefone para o centro oficial do MassHealth. O Conductor não fala no seu lugar.",
        agencyLabel: "MassHealth Customer Service",
        script: englishScript?.trim().isNotEmpty == true ? englishScript! : "Hello, my name is [your name]. I need help with MassHealth. I would like to [apply / renew my coverage / replace my card]. I live in [city], Massachusetts. I would also like a Portuguese or Spanish interpreter if one is available. Thank you.",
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
    final stateName = state?.name ?? (es ? "tu estado" : "o seu estado");
    final agency = state?.agency ?? (es ? "DMV del estado" : "DMV do estado");
    final url = state?.url ?? StateDmvs.usaGovDirectory;
    return _TaskSpec(
      storageKey: "conductor.dmv.${state?.code ?? "other"}",
      prepTitle: es ? "Preparar el DMV" : "Preparar o DMV",
      prepIntro: es
          ? "Cada estado tiene su propio DMV. Prepara el pedido para $stateName. Tú entras al sitio oficial y envías."
          : "Cada estado tem o próprio DMV. Prepare o pedido para $stateName. Você entra no site oficial e envia.",
      officialUrl: url,
      packetSteps: (name, city, detail) => es
          ? [
              if (name.isNotEmpty) "Nombre: $name",
              if (city.isNotEmpty) "Ciudad: $city",
              "Estado: $stateName",
              if (detail.isNotEmpty) "Pedido: $detail",
              "Abre el sitio oficial de $agency.",
              "Entra tú mismo si el estado pide una cuenta. Conductor no pide la contraseña.",
              "Confirma en el sitio si puedes renovar en línea o si necesitas una cita.",
            ]
          : [
              if (name.isNotEmpty) "Nome: $name",
              if (city.isNotEmpty) "Cidade: $city",
              "Estado: $stateName",
              if (detail.isNotEmpty) "Pedido: $detail",
              "Abra o site oficial de $agency.",
              "Entre você mesmo se o estado pedir uma conta. O Conductor não pede a senha.",
              "Confirme no site se você pode renovar online ou se precisa de horário.",
            ],
      callTitle: es ? "Llamar al DMV" : "Ligar para o DMV",
      callIntro: es
          ? "El teléfono cambia en cada estado. Abre el sitio oficial y llama desde tu teléfono."
          : "O telefone muda em cada estado. Abra o site oficial e ligue do seu telefone.",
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
