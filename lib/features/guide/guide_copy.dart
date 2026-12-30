import "../../core/locale_config.dart";

class GuideCopy {
  const GuideCopy._(this.language);

  final String language;

  static GuideCopy of(String language) =>
      GuideCopy._(LocaleConfig.normalize(language));

  String _pick(String pt, String es, String en) {
    if (language == "es") return es;
    if (language == "en") return en;
    return pt;
  }

  String get disclaimerShort => _pick(
    "O Elpis não é advogado e isto não é aconselhamento jurídico.",
    "Elpis no es abogado y esto no es asesoramiento legal.",
    "Elpis is not a lawyer and this is not legal advice.",
  );

  String get disclaimer => _pick(
    "O Elpis não é um advogado. Isto não é aconselhamento jurídico. Confirme taxas, prazos e regras no site oficial.",
    "Elpis no es un abogado. Esto no es asesoramiento legal. Confirma tarifas, plazos y reglas en el sitio oficial.",
    "Elpis is not a lawyer. This is not legal advice. Confirm fees, deadlines, and rules on the official site.",
  );

  String get immigrationHelp => _pick(
    "Para imigração ou USCIS, fale com um representante acreditado ou um advogado de imigração. O Elpis não entra na sua conta e não envia pedidos.",
    "Para inmigración o USCIS, habla con un representante acreditado o un abogado de inmigración. Elpis no entra en tu cuenta ni envía solicitudes.",
    "For immigration or USCIS, talk to an accredited representative or an immigration lawyer. Elpis does not sign in or file for you.",
  );

  String get findLegalHelp => _pick(
    "Encontrar ajuda jurídica oficial",
    "Encontrar ayuda legal oficial",
    "Find official legal help",
  );

  String get accreditedRoster => _pick(
    "Lista de representantes acreditados",
    "Lista de representantes acreditados",
    "Accredited representative roster",
  );

  String get openChecklist => _pick(
    "Abrir checklist",
    "Abrir lista",
    "Open checklist",
  );

  String get makeChecklist => _pick(
    "Montar checklist",
    "Armar lista",
    "Make a checklist",
  );

  String get checklistTitle => _pick(
    "Checklist",
    "Lista",
    "Checklist",
  );

  String get documents => _pick("Documentos", "Documentos", "Documents");
  String get deadlines => _pick("Prazos", "Plazos", "Deadlines");
  String get locations => _pick("Onde ir", "Dónde ir", "Where to go");
  String get officialLinks => _pick(
    "Sites oficiais",
    "Sitios oficiales",
    "Official sites",
  );
  String get officialHandoff => _pick(
    "Você entra, envia e paga no site oficial. O Elpis não faz login por você.",
    "Tú entras, envías y pagas en el sitio oficial. Elpis no inicia sesión por ti.",
    "You sign in, submit, and pay on the official site. Elpis never logs in for you.",
  );
  String get askFollowUp => _pick(
    "Perguntar ao Elpis",
    "Preguntar a Elpis",
    "Ask Elpis",
  );
  String get followUpHint => _pick(
    "Pergunte sobre este checklist",
    "Pregunta sobre esta lista",
    "Ask about this checklist",
  );
  String get progressSaved => _pick(
    "Progresso salvo na sua conta.",
    "Progreso guardado en tu cuenta.",
    "Progress saved to your account.",
  );
  String get progressLocal => _pick(
    "Progresso salvo neste aparelho.",
    "Progreso guardado en este dispositivo.",
    "Progress saved on this device.",
  );
  String get loadingPlan => _pick(
    "Montando o checklist…",
    "Armando la lista…",
    "Building the checklist…",
  );
  String get planFailed => _pick(
    "Não consegui montar o checklist. Tente de novo.",
    "No pude armar la lista. Inténtalo de nuevo.",
    "I could not build the checklist. Try again.",
  );
  String get retry => _pick("Tentar de novo", "Reintentar", "Try again");
  String get goalLabel => _pick(
    "O que você precisa resolver?",
    "¿Qué necesitas resolver?",
    "What do you need to get done?",
  );
  String get startChecklist => _pick(
    "Começar",
    "Empezar",
    "Start",
  );
  String progressLabel(int done, int total) => _pick(
    "$done de $total passos",
    "$done de $total pasos",
    "$done of $total steps",
  );

  String get phoneTitle => _pick(
    "Ensaio de ligação",
    "Ensayo de llamada",
    "Call rehearsal",
  );
  String get phoneIntro => _pick(
    "Descreva a ligação. O Elpis prepara um roteiro em inglês, a tradução e um ensaio com voz. A ligação sai do seu telefone.",
    "Describe la llamada. Elpis prepara un guion en inglés, la traducción y un ensayo con voz. La llamada sale de tu teléfono.",
    "Describe the call. Elpis prepares an English script, the translation, and spoken practice. The call stays on your phone.",
  );
  String get phoneHint => _pick(
    "Exemplo: ligar para o MassHealth para renovar a cobertura",
    "Ejemplo: llamar a MassHealth para renovar la cobertura",
    "Example: calling MassHealth to renew coverage",
  );
  String get buildScript => _pick(
    "Preparar o roteiro",
    "Preparar el guion",
    "Prepare the script",
  );
  String get englishScript => _pick(
    "Na ligação, diga",
    "En la llamada, di",
    "On the call, say",
  );
  String get translation => _pick("Tradução", "Traducción", "Translation");
  String get keyPhrases => _pick(
    "Frases-chave",
    "Frases clave",
    "Key phrases",
  );
  String get likelyQuestions => _pick(
    "Perguntas prováveis",
    "Preguntas probables",
    "Likely questions",
  );
  String get practice => _pick("Praticar em voz alta", "Practicar en voz alta", "Practice out loud");
  String get playLine => _pick("Ouvir", "Escuchar", "Play");
  String get nextLine => _pick("Próxima fala", "Siguiente línea", "Next line");
  String get practiceDone => _pick(
    "Ensaio concluído. Quando estiver pronto, ligue você mesmo.",
    "Ensayo terminado. Cuando estés listo, llama tú mismo.",
    "Practice finished. When you are ready, place the call yourself.",
  );
  String get theySay => _pick("Eles dizem", "Ellos dicen", "They say");
  String get youSay => _pick("Você diz", "Tú dices", "You say");
  String get noLiveCall => _pick(
    "O Elpis não faz a ligação. Use o seu telefone.",
    "Elpis no hace la llamada. Usa tu teléfono.",
    "Elpis does not place the call. Use your own phone.",
  );
  String get scriptFailed => _pick(
    "Não consegui preparar o roteiro. Tente de novo.",
    "No pude preparar el guion. Inténtalo de nuevo.",
    "I could not prepare the script. Try again.",
  );
  String get loadingScript => _pick(
    "Preparando o roteiro…",
    "Preparando el guion…",
    "Preparing the script…",
  );
  String get cannotOpen => _pick(
    "Não consegui abrir",
    "No pude abrir",
    "Could not open",
  );
  String get tasksTitle => _pick(
    "Seus checklists",
    "Tus listas",
    "Your checklists",
  );
}
