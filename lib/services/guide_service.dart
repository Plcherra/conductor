import "dart:convert";

import "../core/locale_config.dart";
import "../models/phone_script.dart";
import "../models/task_plan.dart";
import "detect.dart";
import "elpis_supabase.dart";

class GuideFailure implements Exception {
  const GuideFailure(this.code);
  final String code;
}

class GuideService {
  const GuideService();

  bool get usesLive => ElpisSupabase.ready;

  Future<TaskPlan> buildTaskPlan({
    required String goal,
    required String language,
    String? conversationId,
    String? planId,
    String? stateCode,
  }) async {
    if (usesLive) {
      return _liveTaskPlan(
        goal: goal,
        language: language,
        conversationId: conversationId,
        planId: planId,
      );
    }
    return mockTaskPlan(
      goal: goal,
      language: language,
      conversationId: conversationId,
      planId: planId,
      stateCode: stateCode,
    );
  }

  Future<PhoneScript> buildPhoneScript({
    required String description,
    required String language,
  }) async {
    if (usesLive) {
      return _livePhoneScript(description: description, language: language);
    }
    return mockPhoneScript(description: description, language: language);
  }

  Future<TaskPlan> _liveTaskPlan({
    required String goal,
    required String language,
    String? conversationId,
    String? planId,
  }) async {
    final data = await _invoke("task-plan", {
      "goal": goal,
      "conversationId": conversationId,
      "planId": planId,
    });
    return TaskPlan.fromJson({
      ...data,
      "language": data["language"] ?? language,
      "goal": data["goal"] ?? goal,
    });
  }

  Future<PhoneScript> _livePhoneScript({
    required String description,
    required String language,
  }) async {
    final data = await _invoke("phone-script", {"description": description});
    return PhoneScript.fromJson({
      ...data,
      "language": data["language"] ?? language,
    });
  }

  Future<Map<String, dynamic>> _invoke(
    String name,
    Map<String, dynamic> body,
  ) async {
    final client = ElpisSupabase.client;
    if (client == null) throw const GuideFailure("failed");
    try {
      final response = await client.functions.invoke(name, body: body);
      final data = _asMap(response.data);
      final error = data["error"] as String?;
      if (error != null) throw GuideFailure(error);
      return data;
    } on GuideFailure {
      rethrow;
    } catch (_) {
      throw const GuideFailure("failed");
    }
  }

  Map<String, dynamic> _asMap(Object? data) {
    if (data is Map<String, dynamic>) return data;
    if (data is Map) return Map<String, dynamic>.from(data);
    if (data is String && data.isNotEmpty) {
      final decoded = jsonDecode(data);
      if (decoded is Map) return Map<String, dynamic>.from(decoded);
    }
    return <String, dynamic>{};
  }
}

TaskPlan mockTaskPlan({
  required String goal,
  required String language,
  String? conversationId,
  String? planId,
  String? stateCode,
}) {
  final lang = LocaleConfig.normalize(language);
  final intent = detectIntent(goal);
  final immigration = intent == "uscis_case" ||
      RegExp(r"uscis|imigra|inmigra|immigra", caseSensitive: false)
          .hasMatch(goal);
  final now = DateTime.now();
  final id = planId ?? "t-${now.microsecondsSinceEpoch}";
  final pack = _mockPack(lang, intent, immigration, stateCode);
  return TaskPlan(
    id: id,
    conversationId: conversationId,
    goal: goal,
    language: lang,
    title: pack.title,
    summary: pack.summary,
    topic: immigration ? "immigration" : pack.topic,
    steps: pack.steps,
    documents: pack.documents,
    officialLinks: pack.links,
    deadlines: pack.deadlines,
    locations: pack.locations,
    checkedStepIds: const [],
    updatedAt: now,
    source: "mock",
  );
}

PhoneScript mockPhoneScript({
  required String description,
  required String language,
}) {
  final lang = LocaleConfig.normalize(language);
  final interpreter = lang == "es"
      ? "I would also like a Spanish interpreter if one is available."
      : lang == "pt"
      ? "I would also like a Portuguese interpreter if one is available."
      : "";
  final topic = _englishCallTopic(description);
  final opening =
      "Hello, my name is [your name]. I am calling about $topic. $interpreter Thank you."
          .replaceAll(RegExp(r"\s+"), " ")
          .trim();
  final translation = switch (lang) {
    "es" =>
      "Hola, me llamo [tu nombre]. Llamo por: $description. También quisiera un intérprete de español si hay uno disponible. Gracias.",
    "en" => opening,
    _ =>
      "Olá, meu nome é [seu nome]. Estou ligando sobre: $description. Também gostaria de um intérprete de português se houver. Obrigada.",
  };
  return PhoneScript(
    title: lang == "es"
        ? "Llamada en inglés"
        : lang == "en"
        ? "English call"
        : "Ligação em inglês",
    englishScript: opening,
    translation: translation,
    keyPhrases: [
      PhonePhrase(
        english: "Can you speak slowly, please?",
        translation: lang == "es"
            ? "¿Puede hablar despacio, por favor?"
            : lang == "en"
            ? "Can you speak slowly, please?"
            : "Pode falar mais devagar, por favor?",
      ),
      PhonePhrase(
        english: "I would like an interpreter.",
        translation: lang == "es"
            ? "Quisiera un intérprete."
            : lang == "en"
            ? "I would like an interpreter."
            : "Eu gostaria de um intérprete.",
      ),
    ],
    likelyQuestions: [
      PhoneQuestion(
        question: "Can I have your full name, please?",
        answerEnglish: "My name is [your name].",
        answerTranslation: lang == "es"
            ? "Me llamo [tu nombre]."
            : lang == "en"
            ? "My name is [your name]."
            : "Meu nome é [seu nome].",
      ),
    ],
    practiceTurns: [
      const PhoneTurn(
        speaker: "them",
        english: "Thank you for calling. How can I help you?",
      ),
      PhoneTurn(speaker: "you", english: opening, translation: translation),
      const PhoneTurn(
        speaker: "them",
        english: "Can I have your full name, please?",
      ),
      const PhoneTurn(speaker: "you", english: "My name is [your name]."),
    ],
    language: lang,
    source: "mock",
  );
}

String _englishCallTopic(String description) {
  final text = description.toLowerCase();
  if (text.contains("masshealth")) return "MassHealth coverage";
  if (text.contains("mychart")) return "MyChart";
  if (text.contains("uscis")) return "my USCIS case";
  if (text.contains("rmv") || text.contains("dmv")) {
    return "my RMV or DMV request";
  }
  if (RegExp(r"clinic|cl[ií]nica|doctor|m[eé]dico").hasMatch(text)) {
    return "a clinic appointment";
  }
  if (RegExp(r"placa|plate").hasMatch(text)) return "my vehicle registration";
  return "this request";
}

class _MockPack {
  const _MockPack({
    required this.title,
    required this.summary,
    required this.topic,
    required this.steps,
    required this.documents,
    required this.links,
    required this.deadlines,
    required this.locations,
  });

  final String title;
  final String summary;
  final String topic;
  final List<TaskStep> steps;
  final List<String> documents;
  final List<OfficialLink> links;
  final List<String> deadlines;
  final List<String> locations;
}

_MockPack _mockPack(
  String language,
  String intent,
  bool immigration,
  String? stateCode,
) {
  if (immigration) {
    return _MockPack(
      title: language == "es"
          ? "Estado del caso USCIS"
          : language == "en"
          ? "USCIS case status"
          : "Status do caso no USCIS",
      summary: language == "es"
          ? "Consulta el estado en el sitio oficial. Elpis no es un abogado."
          : language == "en"
          ? "Check status on the official site. Elpis is not a lawyer."
          : "Consulte o status no site oficial. O Elpis não é advogado.",
      topic: "immigration",
      steps: [
        TaskStep(
          id: "s1",
          title: language == "es"
              ? "Ten a mano el número de recibo"
              : language == "en"
              ? "Have the receipt number ready"
              : "Tenha o número do recibo em mãos",
        ),
        TaskStep(
          id: "s2",
          title: language == "es"
              ? "Abre Case Status y pega el número tú mismo"
              : language == "en"
              ? "Open Case Status and paste the number yourself"
              : "Abra o Case Status e cole o número você mesmo",
          where: "https://egov.uscis.gov/casestatus/landing.do",
        ),
        TaskStep(
          id: "s3",
          title: language == "es"
              ? "Si el aviso no está claro, busca un representante acreditado"
              : language == "en"
              ? "If the notice is unclear, find an accredited representative"
              : "Se o aviso não estiver claro, procure um representante acreditado",
        ),
      ],
      documents: [
        language == "es"
            ? "Carta de USCIS con el número de recibo"
            : language == "en"
            ? "USCIS letter with the receipt number"
            : "Carta do USCIS com o número do recibo",
      ],
      links: [
        const OfficialLink(
          label: "USCIS Case Status",
          url: "https://egov.uscis.gov/casestatus/landing.do",
        ),
        OfficialLink(
          label: language == "es"
              ? "Ayuda legal oficial"
              : language == "en"
              ? "Find legal services"
              : "Ajuda jurídica oficial",
          url: "https://www.uscis.gov/avoid-scams/find-legal-services",
        ),
      ],
      deadlines: const [],
      locations: [
        language == "es" ? "En línea" : language == "en" ? "Online" : "Online",
      ],
    );
  }

  final plate = intent == "plate_renewal";
  final appointment = intent == "rmv_appointment";
  final masshealth = intent == "masshealth";
  final mychart = intent == "mychart";
  final title = plate
      ? (language == "es"
            ? "Renovar la placa"
            : language == "en"
            ? "Renew the plate"
            : "Renovar a placa")
      : appointment
      ? (language == "es"
            ? "Cita en el RMV"
            : language == "en"
            ? "RMV appointment"
            : "Horário no RMV")
      : masshealth
      ? "MassHealth"
      : mychart
      ? "MyChart"
      : (language == "es"
            ? "Renovación de licencia"
            : language == "en"
            ? "License renewal"
            : "Renovação da carteira");

  final myRmv = const OfficialLink(
    label: "myRMV",
    url: "https://www.mass.gov/myrmv",
  );
  return _MockPack(
    title: title,
    summary: language == "es"
        ? "Sigue la lista y termina en el sitio oficial. Elpis no inicia sesión por ti."
        : language == "en"
        ? "Follow the checklist and finish on the official site. Elpis never logs in for you."
        : "Siga a lista e termine no site oficial. O Elpis não entra na sua conta.",
    topic: masshealth || mychart ? "health" : "dmv",
    steps: [
      TaskStep(
        id: "s1",
        title: language == "es"
            ? "Reúne los documentos de la lista"
            : language == "en"
            ? "Gather the documents on this list"
            : "Separe os documentos desta lista",
      ),
      TaskStep(
        id: "s2",
        title: language == "es"
            ? "Confirma tasas y requisitos en el sitio oficial"
            : language == "en"
            ? "Confirm fees and requirements on the official site"
            : "Confirme taxas e requisitos no site oficial",
        where: plate || appointment || intent.startsWith("rmv")
            ? "myRMV"
            : (stateCode ?? "MA"),
      ),
      TaskStep(
        id: "s3",
        title: language == "es"
            ? "Entra, envía y paga tú mismo"
            : language == "en"
            ? "Sign in, submit, and pay yourself"
            : "Entre, envie e pague você mesmo",
      ),
      TaskStep(
        id: "s4",
        title: language == "es"
            ? "Guarda el comprobante"
            : language == "en"
            ? "Save the confirmation"
            : "Guarde o comprovante",
      ),
    ],
    documents: [
      language == "es"
          ? "Identificación con foto"
          : language == "en"
          ? "Photo ID"
          : "Identidade com foto",
      if (plate)
        language == "es"
            ? "Número de placa y seguro activo"
            : language == "en"
            ? "Plate number and active insurance"
            : "Número da placa e seguro ativo",
    ],
    links: [
      if (masshealth)
        const OfficialLink(
          label: "MassHealth",
          url:
              "https://www.mass.gov/how-to/apply-for-masshealth-the-health-safety-net-or-the-childrens-medical-security-plan",
        )
      else if (mychart)
        const OfficialLink(
          label: "MyChart",
          url: "https://www.mychart.org/l/en-us/login/",
        )
      else
        myRmv,
    ],
    deadlines: [
      language == "es"
          ? "Revisa la fecha en el aviso oficial"
          : language == "en"
          ? "Check the date on the official notice"
          : "Confira a data no aviso oficial",
    ],
    locations: [
      language == "es"
          ? "En línea o en la oficina oficial"
          : language == "en"
          ? "Online or at the official office"
          : "Online ou na agência oficial",
    ],
  );
}
