class UiCopy {
  const UiCopy({
    required this.tagline,
    required this.emptyTitle,
    required this.emptyBody,
    required this.composerHint,
    required this.send,
    required this.history,
    required this.newChat,
    required this.historyEmpty,
    required this.nextSteps,
    required this.englishScript,
    required this.copyScript,
    required this.copied,
    required this.voiceSoon,
    required this.localMode,
    required this.connectedMode,
    required this.errorRetry,
    required this.thinking,
    required this.tryExample,
    required this.saveFailed,
    required this.syncFailed,
    required this.retry,
  });

  final String tagline;
  final String emptyTitle;
  final String emptyBody;
  final String composerHint;
  final String send;
  final String history;
  final String newChat;
  final String historyEmpty;
  final String nextSteps;
  final String englishScript;
  final String copyScript;
  final String copied;
  final String voiceSoon;
  final String localMode;
  final String connectedMode;
  final String errorRetry;
  final String thinking;
  final String tryExample;
  final String saveFailed;
  final String syncFailed;
  final String retry;

  static UiCopy of(String language) => language == "es" ? spanish : portuguese;

  static const portuguese = UiCopy(
    tagline: "Seu guia calmo para a vida nos EUA",
    emptyTitle: "Como posso ajudar hoje?",
    emptyBody: "Fale em português ou espanhol. Posso ajudar com RMV, DMV de outros estados, MyChart, MassHealth e ligações em inglês.",
    composerHint: "Escreva aqui",
    send: "Enviar",
    history: "Conversas",
    newChat: "Nova conversa",
    historyEmpty: "Suas conversas aparecem aqui.",
    nextSteps: "Próximos passos",
    englishScript: "Na ligação, diga",
    copyScript: "Copiar",
    copied: "Roteiro copiado",
    voiceSoon:
        "A voz chega em breve. Por agora, escreva em português ou espanhol.",
    localMode: "Assistente local",
    connectedMode: "Conectado",
    errorRetry: "Não consegui responder agora. Tente de novo.",
    thinking: "Conductor está pensando",
    tryExample: "Experimente um exemplo",
    saveFailed: "Não foi possível salvar a conversa. Tente de novo.",
    syncFailed: "Não foi possível sincronizar as conversas. Tente de novo.",
    retry: "Tentar de novo",
  );

  static const spanish = UiCopy(
    tagline: "Tu guía serena para la vida en EE. UU.",
    emptyTitle: "¿Cómo puedo ayudarte hoy?",
    emptyBody: "Habla en español o portugués. Puedo ayudarte con el RMV, el DMV de otros estados, MyChart, MassHealth y llamadas en inglés.",
    composerHint: "Escribe aquí",
    send: "Enviar",
    history: "Conversaciones",
    newChat: "Nueva conversación",
    historyEmpty: "Tus conversaciones aparecen aquí.",
    nextSteps: "Siguientes pasos",
    englishScript: "En la llamada, di",
    copyScript: "Copiar",
    copied: "Guion copiado",
    voiceSoon:
        "La voz llega pronto. Por ahora, escribe en español o portugués.",
    localMode: "Asistente local",
    connectedMode: "Conectado",
    errorRetry: "No pude responder ahora. Inténtalo de nuevo.",
    thinking: "Conductor está pensando",
    tryExample: "Prueba un ejemplo",
    saveFailed: "No se pudo guardar la conversación. Inténtalo de nuevo.",
    syncFailed:
        "No se pudieron sincronizar las conversaciones. Inténtalo de nuevo.",
    retry: "Reintentar",
  );
}
