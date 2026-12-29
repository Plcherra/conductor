import "../features/tasks/state_dmvs.dart";
import "../models/user_profile.dart";
import "../models/assistant_reply.dart";
import "../models/chat_message.dart";
import "detect.dart";

class MockAssistant {
  const MockAssistant();

  Future<AssistantReply> respond({
    required String message,
    required String language,
    List<ChatMessage> history = const [],
    String? profileState,
    String? dialect,
    String? countryCode,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 850));
    final detected = detectLanguage(message, fallback: language);
    var intent = detectIntent(message);
    var state = detectStateCode(message);
    final mentionsMassachusetts = RegExp(
      r"rmv|massachusetts|mass\.gov|myrmv",
      caseSensitive: false,
    ).hasMatch(message);
    if (profileState != null &&
        profileState != "MA" &&
        !mentionsMassachusetts &&
        (intent == "rmv_renewal" || intent == "rmv_appointment")) {
      intent = "dmv_other";
      state = profileState;
    }
    if (intent == "dmv_other" && state == null) {
      state = profileState;
    }
    return buildReply(
      message: message,
      language: detected,
      intent: intent,
      history: history,
      state: state,
      dialect: dialect,
      countryCode: countryCode,
    );
  }

  AssistantReply welcome(String language) {
    return buildReply(
      message: language == "es" ? "hola" : "olá",
      language: language,
      intent: "greeting",
    );
  }

  AssistantReply buildReply({
    required String message,
    required String language,
    required String intent,
    List<ChatMessage> history = const [],
    String? state,
    String? dialect,
    String? countryCode,
  }) {
    final lang = language == "es" ? "es" : "pt";
    final pack = _copy[lang]![intent] ?? _copy[lang]!["general_help"]!;
    final resolvedState = state ?? detectStateCode(message);
    final wantsScript = RegExp(
      r"ingl[eê]s|english|liga[cç][aã]o|llamada|roteiro|guion|script|o que eu digo|qu[eé] digo",
      caseSensitive: false,
    ).hasMatch(message);

    var reply = pack.reply;
    if ((countryCode != null && countryCode.isNotEmpty) ||
        (dialect != null && dialect.isNotEmpty)) {
      final country = ProfileCatalog.country(
        countryCode ?? ProfileCatalog.countryForDialect(dialect!),
        language: lang,
      ).label(lang);
      reply = lang == "es"
          ? "$reply\n\nEstoy usando tu perfil: $country."
          : "$reply\n\nEstou usando o seu perfil: $country.";
    }
    if (intent == "dmv_other") {
      final stateName = StateDmvs.byCode(resolvedState)?.name;
      if (stateName != null) {
        reply = lang == "es"
            ? "Vamos a resolver esto en el DMV de $stateName. Cada estado tiene su propio sitio y sus propias reglas.\n\n$reply"
            : "Vamos resolver isso no DMV de $stateName. Cada estado tem o próprio site e as próprias regras.\n\n$reply";
      }
    }
    if (wantsScript && pack.englishScript != null) {
      reply = lang == "es"
          ? "Aquí está el guion en inglés. Puedes leerlo tal cual, o cambiar lo que está entre corchetes."
          : "Aqui está o roteiro em inglês. Você pode ler assim mesmo, ou trocar o que está entre colchetes.";
    }

    return AssistantReply(
      language: lang,
      intent: intent,
      reply: reply,
      nextSteps: pack.nextSteps,
      englishScript: pack.englishScript,
      suggestions: pack.suggestions,
      source: "mock",
      state: resolvedState,
    );
  }
}

class _Pack {
  const _Pack({
    required this.reply,
    required this.nextSteps,
    required this.suggestions,
    this.englishScript,
  });

  final String reply;
  final List<String> nextSteps;
  final List<String> suggestions;
  final String? englishScript;
}

const _copy = {
  "pt": {
    "greeting": _Pack(
      reply: "Olá. Eu sou o Conductor. Posso ajudar você a marcar horários, preparar ligações em inglês e entender formulários de órgãos como o RMV, clínicas e escritórios do governo. O que você precisa resolver hoje?",
      nextSteps: [
        "Conte o que você precisa, em português ou espanhol.",
        "Eu explico os próximos passos com calma.",
        "Se for ligar, eu preparo o que dizer em inglês.",
      ],
      suggestions: [
        "Quero renovar minha carteira de motorista no RMV.",
        "Preciso entrar no MyChart.",
        "Preciso de ajuda com o MassHealth.",
      ],
    ),
    "plate_renewal": _Pack(
      reply: "Vamos renovar a placa. Em Massachusetts isso costuma ser entrar no myRMV, confirmar o veículo, ver a taxa e pagar. O Conductor prepara esses passos. O login, o pagamento e o envio ficam com você no site oficial.\n\nTenha a placa, o seguro ativo e a certeza de que não há tickets, excise tax ou EZ-Pass pendentes. Não coloque a carteira completa nem o SSN aqui.",
      nextSteps: [
        "Confira se o seguro está ativo.",
        "Veja se há tickets, imposto do carro ou EZ-Pass pendentes.",
        "Anote o número e o tipo da placa.",
        "Abra o myRMV, revise a taxa oficial e pague você mesmo.",
      ],
      englishScript: "Hello, my name is [your name]. I need to renew my vehicle registration. My plate number is [plate]. Can you tell me if I can renew online, and what I should do if the insurance is not showing on file? Thank you.",
      suggestions: [
        "O seguro não aparece no RMV.",
        "Preciso marcar horário no RMV.",
        "Prepare a ligação em inglês.",
      ],
    ),
    "uscis_case": _Pack(
      reply: "O status do caso no USCIS pode ser visto no site oficial com o número do recibo. Esse número começa com três letras, como IOE, MSC ou EAC. O Conductor não entra na sua conta do USCIS. Você consulta o status e eu ajudo a entender o recado.",
      nextSteps: [
        "Pegue o número do recibo na carta do USCIS.",
        "Abra o site oficial de Case Status.",
        "Cole o número e leia o status.",
        "Se o recado não estiver claro, traga o texto para eu explicar.",
      ],
      englishScript: "Hello, I am calling about my USCIS case. My receipt number is [receipt number]. Can you tell me the current status, or help me if the online case status is not updating? I would also like a Portuguese or Spanish interpreter if one is available. Thank you.",
      suggestions: [
        "O que significa Case Was Received?",
        "Não acho o número do recibo.",
        "Prepare a ligação em inglês.",
      ],
    ),
    "rmv_renewal": _Pack(
      reply: "Vamos renovar sua carteira de motorista no RMV. Em Massachusetts, a renovação costuma ser feita pelo site do RMV, por correio ou em uma agência, conforme o tipo da sua licença e se ela ainda está válida.\n\nTenha em mãos: sua carteira atual, um comprovante de endereço em Massachusetts e um documento de identidade. Se a licença já venceu há muito tempo, pode ser preciso marcar um horário presencial.\n\nUse os botões abaixo para preparar o pedido, abrir o myRMV ou ligar para o RMV. O login e o envio ficam com você no site oficial.",
      nextSteps: [
        "Confira a data de validade da sua carteira.",
        "Separe identidade, comprovante de endereço e a licença atual.",
        "Veja no site do RMV se a renovação pode ser online.",
        "Se precisar ir pessoalmente, marque um horário antes.",
      ],
      englishScript: "Hello, my name is [your name]. I would like to renew my Massachusetts driver's license. My license number is [number], and it expires on [date]. Can you tell me if I can renew online, or if I need to schedule an appointment at an RMV service center? I can provide proof of Massachusetts residency if needed. Thank you.",
      suggestions: [
        "Prepare a ligação em inglês.",
        "Preciso marcar horário no RMV.",
        "Quais documentos eu levo?",
      ],
    ),
    "rmv_appointment": _Pack(
      reply: "O horário do RMV começa em mass.gov/myRMV, em Schedule a Service Center Appointment. O site pede nome, e-mail e telefone, coloca você numa lista e depois envia um link pessoal que vence em 24 horas. O Conductor prepara o pedido. O captcha, a escolha do horário e a confirmação ficam com você no site oficial.",
      nextSteps: [
        "Diga o serviço e a cidade.",
        "Abra myRMV e peça o horário no site oficial.",
        "Olhe o e-mail: o link pessoal vence em 24 horas.",
        "Leve os documentos pedidos na confirmação.",
      ],
      englishScript: "Hello, I need to schedule an appointment at the RMV. I need help with [renewing my license / a first license / an address change]. I live in [city], Massachusetts. What is the next available appointment, and which documents should I bring? My name is [your name], and my phone number is [number]. Thank you.",
      suggestions: [
        "Quero renovar minha carteira.",
        "O que eu digo quando ligar?",
        "Quais documentos eu levo?",
      ],
    ),
    "mychart": _Pack(
      reply: "O MyChart é o portal do seu hospital ou clínica, não um site único para todos. Use os botões abaixo para preparar o pedido, abrir o buscador oficial Find your MyChart e treinar a ligação. Você entra com o seu usuário. O Conductor não pede a senha e não envia nada por você.",
      nextSteps: [
        "Anote o nome do hospital ou da clínica.",
        "Abra Find your MyChart e busque essa organização.",
        "Entre você mesmo, ou use o código de ativação se ainda não tem conta.",
        "Se precisar, ligue para o telefone que está no cartão ou no site da clínica.",
      ],
      englishScript: "Hello, my name is [your name]. I need help with my MyChart account. I would like to [schedule an appointment / see my test results / send a message to my doctor]. Can you help me, or tell me the MyChart website for this clinic? Thank you.",
      suggestions: [
        "Não consigo entrar no MyChart.",
        "Quero marcar consulta pelo MyChart.",
        "Prepare a ligação em inglês.",
      ],
    ),
    "masshealth": _Pack(
      reply: "O MassHealth é o seguro de saúde de Massachusetts. Você pode pedir, renovar ou tirar dúvidas pelo site oficial ou pelo telefone 800-841-2900, que tem intérprete.\n\nUse os botões abaixo para montar o pacote, abrir a página oficial e ligar. A conta MA Login, o envio e os documentos ficam com você.",
      nextSteps: [
        "Separe identidade, renda e informações da casa.",
        "Se tiver menos de 65 anos, a via mais rápida é uma conta MA Login.",
        "Abra a página oficial de inscrição do MassHealth.",
        "Não digite SSN nem senha neste chat.",
      ],
      englishScript: "Hello, my name is [your name]. I need help with MassHealth. I would like to [apply / renew my coverage / replace my card]. I live in [city], Massachusetts. I would also like a Portuguese interpreter if one is available. Thank you.",
      suggestions: [
        "Quero me inscrever no MassHealth.",
        "Preciso renovar o MassHealth.",
        "Prepare a ligação em inglês.",
      ],
    ),
    "dmv_other": _Pack(
      reply: "Cada estado tem o próprio DMV, com regras e site diferentes do RMV de Massachusetts. Use os botões abaixo para preparar o pedido, escolher o estado e abrir o site oficial. O login e o envio ficam com você.",
      nextSteps: [
        "Diga o estado da sua carteira, se ainda não disse.",
        "Confira a validade e os documentos pedidos.",
        "Abra o site oficial desse estado.",
        "Se precisar ligar, use o telefone que aparece no site oficial.",
      ],
      englishScript: "Hello, my name is [your name]. I would like to renew my driver's license. Can you tell me if I can renew online, or if I need an appointment? Thank you.",
      suggestions: [
        "Quero renovar a carteira na Califórnia.",
        "Preciso do DMV do Texas.",
        "Prepare a ligação em inglês.",
      ],
    ),
    "clinic_appointment": _Pack(
      reply: "Posso ajudar você a marcar uma consulta. Primeiro, confirme se é uma clínica de atenção primária, um especialista ou um pronto atendimento. Tenha o nome completo, data de nascimento, telefone e, se tiver, o cartão do seguro.\n\nSe a recepção falar só inglês, use o roteiro abaixo. Se for uma emergência, ligue 911.",
      nextSteps: [
        "Anote o motivo da consulta em uma frase simples.",
        "Tenha seguro, identidade e lista de remédios.",
        "Ligue ou use o portal da clínica.",
        "Peça um intérprete se precisar: “I need a Portuguese interpreter.”",
      ],
      englishScript: "Hello, my name is [your name]. I would like to schedule an appointment with a doctor. I am a new / returning patient. The reason for my visit is [reason]. My date of birth is [date], and my phone number is [number]. I have [insurance name], member ID [id]. Do you have availability this week? If possible, I would also like a Portuguese interpreter. Thank you.",
      suggestions: [
        "É a primeira vez nessa clínica.",
        "Preciso de um intérprete.",
        "Prepare a ligação em inglês.",
      ],
    ),
    "government_office": _Pack(
      reply: "Escritórios do governo nos EUA quase sempre pedem horário marcado, documentos originais e, às vezes, um formulário preenchido antes da visita. Diga qual órgão é — imigração, Social Security, prefeitura, IRS — e o que você precisa resolver. Eu organizo os passos e o que dizer em inglês.",
      nextSteps: [
        "Confirme o nome do órgão e o motivo da visita.",
        "Veja no site oficial se precisa de appointment.",
        "Separe identidade, comprovantes e cartas que você recebeu.",
        "Chegue cedo e peça intérprete se o atendimento for só em inglês.",
      ],
      englishScript: "Hello, my name is [your name]. I received a letter from your office about [topic], and I need help understanding the next step. I would like to schedule an appointment or speak with someone who can assist me. I can bring my ID and the letter. Is an interpreter available? Thank you.",
      suggestions: [
        "Recebi uma carta do governo.",
        "Preciso marcar um horário.",
        "Prepare a ligação em inglês.",
      ],
    ),
    "form_help": _Pack(
      reply: "Posso ajudar a entender um formulário campo a campo. Diga o nome do formulário ou envie as perguntas que estão confusas — por exemplo nome, endereço, Social Security Number ou status migratório.\n\nNão envie números completos de documentos neste chat de protótipo. Use exemplos como “meu SSN” ou “meu endereço”.",
      nextSteps: [
        "Diga o nome do formulário e o órgão.",
        "Liste os campos que você não entendeu.",
        "Eu explico o que cada campo pede, em português.",
        "Revise tudo antes de assinar ou enviar.",
      ],
      englishScript: "Hello, I need help completing a form from your office. I do not understand some of the questions, especially [field names]. Can someone explain what information is required, or is there a version with instructions in Portuguese or Spanish? Thank you.",
      suggestions: [
        "O que significa Social Security Number?",
        "Como preencho o endereço?",
        "Prepare a ligação em inglês.",
      ],
    ),
    "general_help": _Pack(
      reply: "Entendi. Posso orientar em tarefas do dia a dia nos EUA: RMV, clínica, órgãos do governo e formulários. Conte um pouco mais — o que você precisa fazer, em qual cidade, e se já tentou ligar ou entrar no site.",
      nextSteps: [
        "Diga o objetivo em uma frase.",
        "Inclua a cidade, se souber.",
        "Eu devolvo os próximos passos e um roteiro em inglês, se ajudar.",
      ],
      englishScript: "Hello, my name is [your name]. I need help with [task]. I speak Portuguese and I would like assistance in simple English, or with an interpreter if one is available. Thank you.",
      suggestions: [
        "Quero renovar minha carteira de motorista no RMV.",
        "Preciso marcar horário no RMV.",
        "Preciso de ajuda com um formulário.",
      ],
    ),
  },
  "es": {
    "greeting": _Pack(
      reply: "Hola. Soy Conductor. Puedo ayudarte a pedir citas, preparar llamadas en inglés y entender formularios de oficinas como el RMV, clínicas y agencias del gobierno. ¿Qué necesitas resolver hoy?",
      nextSteps: [
        "Cuéntame qué necesitas, en español o portugués.",
        "Te explico los siguientes pasos con calma.",
        "Si vas a llamar, preparo lo que debes decir en inglés.",
      ],
      suggestions: [
        "Necesito hacer una cita en la clínica.",
        "Necesito entrar a MyChart.",
        "Necesito ayuda con MassHealth.",
      ],
    ),
    "plate_renewal": _Pack(
      reply: "Vamos a renovar la placa. En Massachusetts eso suele ser entrar a myRMV, confirmar el vehículo, ver la tarifa y pagar. Conductor prepara esos pasos. El inicio de sesión, el pago y el envío quedan contigo en el sitio oficial.\n\nTen la placa, el seguro activo y la certeza de que no hay tickets, excise tax ni EZ-Pass pendientes. No pongas aquí la licencia completa ni el SSN.",
      nextSteps: [
        "Confirma que el seguro está activo.",
        "Revisa si hay tickets, impuesto del carro o EZ-Pass pendientes.",
        "Anota el número y el tipo de placa.",
        "Abre myRMV, revisa la tarifa oficial y paga tú mismo.",
      ],
      englishScript: "Hello, my name is [your name]. I need to renew my vehicle registration. My plate number is [plate]. Can you tell me if I can renew online, and what I should do if the insurance is not showing on file? Thank you.",
      suggestions: [
        "El seguro no aparece en el RMV.",
        "Necesito una cita en el RMV.",
        "Prepara la llamada en inglés.",
      ],
    ),
    "uscis_case": _Pack(
      reply: "El estado del caso en USCIS se puede ver en el sitio oficial con el número de recibo. Ese número empieza con tres letras, como IOE, MSC o EAC. Conductor no entra a tu cuenta de USCIS. Tú consultas el estado y yo ayudo a entender el mensaje.",
      nextSteps: [
        "Toma el número de recibo de la carta de USCIS.",
        "Abre el sitio oficial de Case Status.",
        "Pega el número y lee el estado.",
        "Si el mensaje no está claro, tráelo para que yo lo explique.",
      ],
      englishScript: "Hello, I am calling about my USCIS case. My receipt number is [receipt number]. Can you tell me the current status, or help me if the online case status is not updating? I would also like a Portuguese or Spanish interpreter if one is available. Thank you.",
      suggestions: [
        "¿Qué significa Case Was Received?",
        "No encuentro el número de recibo.",
        "Prepara la llamada en inglés.",
      ],
    ),
    "rmv_renewal": _Pack(
      reply: "Vamos a renovar tu licencia de conducir en el RMV. En Massachusetts, la renovación suele hacerse en el sitio del RMV, por correo o en una oficina, según el tipo de licencia y si todavía está vigente.\n\nTen a mano: tu licencia actual, un comprobante de domicilio en Massachusetts y una identificación. Si la licencia venció hace tiempo, puede que necesites una cita presencial.\n\nUsa los botones de abajo para preparar la solicitud, abrir myRMV o llamar al RMV. El inicio de sesión y el envío quedan contigo en el sitio oficial.",
      nextSteps: [
        "Revisa la fecha de vencimiento de tu licencia.",
        "Reúne identificación, comprobante de domicilio y la licencia actual.",
        "Confirma en el sitio del RMV si puedes renovar en línea.",
        "Si debes ir en persona, pide una cita antes.",
      ],
      englishScript: "Hello, my name is [your name]. I would like to renew my Massachusetts driver's license. My license number is [number], and it expires on [date]. Can you tell me if I can renew online, or if I need to schedule an appointment at an RMV service center? I can provide proof of Massachusetts residency if needed. Thank you.",
      suggestions: [
        "Prepara la llamada en inglés.",
        "Necesito una cita en el RMV.",
        "¿Qué documentos debo llevar?",
      ],
    ),
    "rmv_appointment": _Pack(
      reply: "La cita del RMV empieza en mass.gov/myRMV, en Schedule a Service Center Appointment. El sitio pide nombre, correo y teléfono, te pone en una lista y después envía un enlace personal que vence en 24 horas. Conductor prepara el pedido. El captcha, la elección del horario y la confirmación quedan contigo en el sitio oficial.",
      nextSteps: [
        "Di el servicio y la ciudad.",
        "Abre myRMV y pide la cita en el sitio oficial.",
        "Revisa el correo: el enlace personal vence en 24 horas.",
        "Lleva los documentos que pide la confirmación.",
      ],
      englishScript: "Hello, I need to schedule an appointment at the RMV. I need help with [renewing my license / a first license / an address change]. I live in [city], Massachusetts. What is the next available appointment, and which documents should I bring? My name is [your name], and my phone number is [number]. Thank you.",
      suggestions: [
        "Quiero renovar mi licencia.",
        "¿Qué digo cuando llame?",
        "¿Qué documentos debo llevar?",
      ],
    ),
    "mychart": _Pack(
      reply: "MyChart es el portal de tu hospital o clínica, no un solo sitio para todos. Usa los botones de abajo para preparar el pedido, abrir el buscador oficial Find your MyChart y practicar la llamada. Tú entras con tu usuario. Conductor no pide la contraseña y no envía nada por ti.",
      nextSteps: [
        "Anota el nombre del hospital o de la clínica.",
        "Abre Find your MyChart y busca esa organización.",
        "Entra tú mismo, o usa el código de activación si aún no tienes cuenta.",
        "Si hace falta, llama al teléfono de tu tarjeta o del sitio de la clínica.",
      ],
      englishScript: "Hello, my name is [your name]. I need help with my MyChart account. I would like to [schedule an appointment / see my test results / send a message to my doctor]. Can you help me, or tell me the MyChart website for this clinic? Thank you.",
      suggestions: [
        "No puedo entrar a MyChart.",
        "Quiero pedir una cita por MyChart.",
        "Prepara la llamada en inglés.",
      ],
    ),
    "masshealth": _Pack(
      reply: "MassHealth es el seguro de salud de Massachusetts. Puedes pedir, renovar o hacer preguntas en el sitio oficial o al 800-841-2900, que tiene intérprete.\n\nUsa los botones de abajo para armar el paquete, abrir la página oficial y llamar. La cuenta MA Login, el envío y los documentos quedan contigo.",
      nextSteps: [
        "Reúne identificación, ingresos e información del hogar.",
        "Si tienes menos de 65 años, lo más rápido es una cuenta MA Login.",
        "Abre la página oficial de solicitud de MassHealth.",
        "No escribas el SSN ni la contraseña en este chat.",
      ],
      englishScript: "Hello, my name is [your name]. I need help with MassHealth. I would like to [apply / renew my coverage / replace my card]. I live in [city], Massachusetts. I would also like a Spanish interpreter if one is available. Thank you.",
      suggestions: [
        "Quiero inscribirme en MassHealth.",
        "Necesito renovar MassHealth.",
        "Prepara la llamada en inglés.",
      ],
    ),
    "dmv_other": _Pack(
      reply: "Cada estado tiene su propio DMV, con reglas y sitio distintos del RMV de Massachusetts. Usa los botones de abajo para preparar el pedido, elegir el estado y abrir el sitio oficial. El inicio de sesión y el envío quedan contigo.",
      nextSteps: [
        "Di el estado de tu licencia, si aún no lo dijiste.",
        "Revisa el vencimiento y los documentos que piden.",
        "Abre el sitio oficial de ese estado.",
        "Si necesitas llamar, usa el teléfono que aparece en el sitio oficial.",
      ],
      englishScript: "Hello, my name is [your name]. I would like to renew my driver's license. Can you tell me if I can renew online, or if I need an appointment? Thank you.",
      suggestions: [
        "Quiero renovar la licencia en California.",
        "Necesito el DMV de Texas.",
        "Prepara la llamada en inglés.",
      ],
    ),
    "clinic_appointment": _Pack(
      reply: "Puedo ayudarte a pedir una cita médica. Primero confirma si es una clínica de atención primaria, un especialista o urgencias. Ten a mano tu nombre completo, fecha de nacimiento, teléfono y, si tienes, la tarjeta del seguro.\n\nSi la recepción solo habla inglés, usa el guion de abajo. Si es una emergencia, llama al 911.",
      nextSteps: [
        "Anota el motivo de la visita en una frase simple.",
        "Ten seguro, identificación y lista de medicinas.",
        "Llama o usa el portal de la clínica.",
        "Pide un intérprete si lo necesitas: “I need a Spanish interpreter.”",
      ],
      englishScript: "Hello, my name is [your name]. I would like to schedule an appointment with a doctor. I am a new / returning patient. The reason for my visit is [reason]. My date of birth is [date], and my phone number is [number]. I have [insurance name], member ID [id]. Do you have availability this week? If possible, I would also like a Spanish interpreter. Thank you.",
      suggestions: [
        "Es mi primera vez en esa clínica.",
        "Necesito un intérprete.",
        "Prepara la llamada en inglés.",
      ],
    ),
    "government_office": _Pack(
      reply: "Las oficinas del gobierno en EE. UU. casi siempre piden cita, documentos originales y, a veces, un formulario llenado antes de la visita. Dime qué agencia es — inmigración, Social Security, ayuntamiento, IRS — y qué necesitas resolver. Organizo los pasos y lo que debes decir en inglés.",
      nextSteps: [
        "Confirma el nombre de la agencia y el motivo de la visita.",
        "Revisa en el sitio oficial si necesitas appointment.",
        "Reúne identificación, comprobantes y cartas que recibiste.",
        "Llega temprano y pide intérprete si atienden solo en inglés.",
      ],
      englishScript: "Hello, my name is [your name]. I received a letter from your office about [topic], and I need help understanding the next step. I would like to schedule an appointment or speak with someone who can assist me. I can bring my ID and the letter. Is an interpreter available? Thank you.",
      suggestions: [
        "Recibí una carta del gobierno.",
        "Necesito pedir una cita.",
        "Prepara la llamada en inglés.",
      ],
    ),
    "form_help": _Pack(
      reply: "Puedo ayudarte a entender un formulario campo por campo. Dime el nombre del formulario o las preguntas que no están claras — por ejemplo nombre, dirección, Social Security Number o estatus migratorio.\n\nNo envíes números completos de documentos en este chat de prototipo. Usa ejemplos como “mi SSN” o “mi dirección”.",
      nextSteps: [
        "Dime el nombre del formulario y la agencia.",
        "Lista los campos que no entendiste.",
        "Te explico qué pide cada campo, en español.",
        "Revisa todo antes de firmar o enviar.",
      ],
      englishScript: "Hello, I need help completing a form from your office. I do not understand some of the questions, especially [field names]. Can someone explain what information is required, or is there a version with instructions in Spanish or Portuguese? Thank you.",
      suggestions: [
        "¿Qué significa Social Security Number?",
        "¿Cómo lleno la dirección?",
        "Prepara la llamada en inglés.",
      ],
    ),
    "general_help": _Pack(
      reply: "Entendido. Puedo orientarte en trámites del día a día en EE. UU.: RMV, clínica, oficinas del gobierno y formularios. Cuéntame un poco más: qué necesitas hacer, en qué ciudad, y si ya intentaste llamar o entrar al sitio.",
      nextSteps: [
        "Di el objetivo en una frase.",
        "Incluye la ciudad, si la sabes.",
        "Te devuelvo los siguientes pasos y un guion en inglés, si ayuda.",
      ],
      englishScript: "Hello, my name is [your name]. I need help with [task]. I speak Spanish and I would like assistance in simple English, or with an interpreter if one is available. Thank you.",
      suggestions: [
        "Necesito hacer una cita en la clínica.",
        "Quiero renovar mi licencia de conducir.",
        "Necesito ayuda con un formulario.",
      ],
    ),
  },
};
