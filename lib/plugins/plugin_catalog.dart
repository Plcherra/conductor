class ConductorPlugin {
  const ConductorPlugin({
    required this.id,
    required this.titlePt,
    required this.titleEs,
    required this.bodyPt,
    required this.bodyEs,
    required this.promptPt,
    required this.promptEs,
  });

  final String id;
  final String titlePt;
  final String titleEs;
  final String bodyPt;
  final String bodyEs;
  final String promptPt;
  final String promptEs;

  String title(String language) => language == "es" ? titleEs : titlePt;
  String body(String language) => language == "es" ? bodyEs : bodyPt;
  String prompt(String language) => language == "es" ? promptEs : promptPt;
}

class PluginCatalog {
  const PluginCatalog._();

  static List<ConductorPlugin> forProfile({
    required String language,
    required String stateCode,
  }) {
    final inMassachusetts = stateCode == "MA";
    return [
      if (inMassachusetts)
        const ConductorPlugin(
          id: "plate",
          titlePt: "Placa do carro",
          titleEs: "Placa del carro",
          bodyPt: "Renovar o registro no myRMV. Você entra e paga.",
          bodyEs: "Renovar el registro en myRMV. Tú entras y pagas.",
          promptPt: "Quero renovar a placa do carro.",
          promptEs: "Quiero renovar la placa del carro.",
        ),
      if (inMassachusetts)
        const ConductorPlugin(
          id: "rmv",
          titlePt: "RMV Massachusetts",
          titleEs: "RMV Massachusetts",
          bodyPt: "Renovar a carteira, marcar horário e abrir o myRMV.",
          bodyEs: "Renovar la licencia, pedir cita y abrir myRMV.",
          promptPt: "Quero renovar minha carteira de motorista no RMV.",
          promptEs: "Quiero renovar mi licencia de conducir en el RMV.",
        )
      else
        ConductorPlugin(
          id: "dmv",
          titlePt: "DMV do seu estado",
          titleEs: "DMV de tu estado",
          bodyPt: "Renovação e site oficial do DMV de $stateCode.",
          bodyEs: "Renovación y sitio oficial del DMV de $stateCode.",
          promptPt: "Quero renovar minha carteira de motorista no meu estado.",
          promptEs: "Quiero renovar mi licencia de conducir en mi estado.",
        ),
      if (inMassachusetts)
        const ConductorPlugin(
          id: "masshealth",
          titlePt: "MassHealth",
          titleEs: "MassHealth",
          bodyPt: "Inscrição, renovação e o telefone oficial.",
          bodyEs: "Inscripción, renovación y el teléfono oficial.",
          promptPt: "Preciso de ajuda com o MassHealth.",
          promptEs: "Necesito ayuda con MassHealth.",
        )
      else
        const ConductorPlugin(
          id: "health",
          titlePt: "Seguro de saúde",
          titleEs: "Seguro de salud",
          bodyPt: "O nome do programa muda em cada estado. Eu ajudo a achar o site oficial.",
          bodyEs: "El nombre del programa cambia en cada estado. Te ayudo a encontrar el sitio oficial.",
          promptPt: "Preciso de ajuda com o seguro de saúde do meu estado.",
          promptEs: "Necesito ayuda con el seguro de salud de mi estado.",
        ),
      const ConductorPlugin(
        id: "mychart",
        titlePt: "MyChart",
        titleEs: "MyChart",
        bodyPt: "Achar o portal do seu hospital e preparar a ligação.",
        bodyEs: "Encontrar el portal de tu hospital y preparar la llamada.",
        promptPt: "Preciso entrar no MyChart.",
        promptEs: "Necesito entrar a MyChart.",
      ),
      const ConductorPlugin(
        id: "clinic",
        titlePt: "Clínica",
        titleEs: "Clínica",
        bodyPt: "Marcar consulta e pedir intérprete.",
        bodyEs: "Pedir cita y solicitar intérprete.",
        promptPt: "Preciso marcar uma consulta na clínica.",
        promptEs: "Necesito hacer una cita en la clínica.",
      ),
      const ConductorPlugin(
        id: "forms",
        titlePt: "Formulários",
        titleEs: "Formularios",
        bodyPt: "Entender campos sem enviar documentos neste chat.",
        bodyEs: "Entender campos sin enviar documentos en este chat.",
        promptPt: "Preciso de ajuda com um formulário.",
        promptEs: "Necesito ayuda con un formulario.",
      ),
    ];
  }
}
