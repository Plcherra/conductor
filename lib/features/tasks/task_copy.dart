class TaskCopy {
  const TaskCopy({
    required this.prepare,
    required this.call,
    required this.openOfficial,
    required this.chooseState,
    required this.privacyNote,
    required this.fullName,
    required this.city,
    required this.detail,
    required this.savePacket,
    required this.packetTitle,
    required this.packetIntro,
    required this.cannotOpen,
    required this.back,
    required this.practice,
    required this.dialNow,
    required this.copyNumber,
    required this.numberCopied,
    required this.practiceTitle,
    required this.theySay,
    required this.youSay,
    required this.nextLine,
    required this.practiceDone,
    required this.searchStates,
    required this.noPhone,
  });

  final String prepare;
  final String call;
  final String openOfficial;
  final String chooseState;
  final String privacyNote;
  final String fullName;
  final String city;
  final String detail;
  final String savePacket;
  final String packetTitle;
  final String packetIntro;
  final String cannotOpen;
  final String back;
  final String practice;
  final String dialNow;
  final String copyNumber;
  final String numberCopied;
  final String practiceTitle;
  final String theySay;
  final String youSay;
  final String nextLine;
  final String practiceDone;
  final String searchStates;
  final String noPhone;

  static TaskCopy of(String language) =>
      language == "es" ? spanish : portuguese;

  static const portuguese = TaskCopy(
    prepare: "Preparar o pedido",
    call: "Ligar",
    openOfficial: "Abrir o site oficial",
    chooseState: "Escolher o estado",
    privacyNote: "O Conductor não pede senha, número completo de documento nem Social Security Number. Isso você digita só no site oficial.",
    fullName: "Nome completo",
    city: "Cidade",
    detail: "O que você precisa resolver",
    savePacket: "Montar o pacote",
    packetTitle: "Seu pacote",
    packetIntro:
        "Use esta lista no site oficial. O login e o envio ficam com você.",
    cannotOpen:
        "Não consegui abrir isso neste aparelho. Copie o link ou o número.",
    back: "Voltar",
    practice: "Treinar a ligação",
    dialNow: "Ligar agora",
    copyNumber: "Copiar número",
    numberCopied: "Número copiado",
    practiceTitle: "Treino da ligação",
    theySay: "Eles dizem",
    youSay: "Você diz",
    nextLine: "Próxima fala",
    practiceDone:
        "Treino concluído. Quando estiver pronto, ligue do seu telefone.",
    searchStates: "Buscar estado",
    noPhone: "O telefone oficial está no site do estado. Abra o site e use o número de lá.",
  );

  static const spanish = TaskCopy(
    prepare: "Preparar la solicitud",
    call: "Llamar",
    openOfficial: "Abrir el sitio oficial",
    chooseState: "Elegir el estado",
    privacyNote: "Conductor no pide contraseña, número completo de documento ni Social Security Number. Eso lo escribes solo en el sitio oficial.",
    fullName: "Nombre completo",
    city: "Ciudad",
    detail: "Qué necesitas resolver",
    savePacket: "Armar el paquete",
    packetTitle: "Tu paquete",
    packetIntro: "Usa esta lista en el sitio oficial. El inicio de sesión y el envío quedan contigo.",
    cannotOpen:
        "No pude abrir esto en este aparato. Copia el enlace o el número.",
    back: "Volver",
    practice: "Practicar la llamada",
    dialNow: "Llamar ahora",
    copyNumber: "Copiar número",
    numberCopied: "Número copiado",
    practiceTitle: "Práctica de la llamada",
    theySay: "Ellos dicen",
    youSay: "Tú dices",
    nextLine: "Siguiente frase",
    practiceDone:
        "Práctica terminada. Cuando estés listo, llama desde tu teléfono.",
    searchStates: "Buscar estado",
    noPhone: "El teléfono oficial está en el sitio del estado. Abre el sitio y usa ese número.",
  );
}
