import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:material_ui/material_ui.dart";

import "../../core/theme.dart";
import "../../features/tasks/state_dmvs.dart";
import "../../models/user_profile.dart";
import "../../state/profile_controller.dart";

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key, this.editing = false});

  final bool editing;

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _name = TextEditingController();
  int _step = 0;
  String _language = "pt";
  String _dialect = "pt-BR";
  String _stateCode = "MA";
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    final profile = ref.read(profileControllerProvider).profile;
    _name.text = profile.displayName;
    _language = profile.language;
    _dialect = profile.dialect;
    _stateCode = profile.stateCode;
    _loaded = true;
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  bool get _es => _language == "es";

  Future<void> _finish() async {
    await ref
        .read(profileControllerProvider.notifier)
        .save(
          UserProfile(
            displayName: _name.text.trim(),
            language: _language,
            dialect: _dialect,
            stateCode: _stateCode,
            completed: true,
          ),
        );
    if (widget.editing && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    if (!_loaded) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: ConductorColors.sage),
        ),
      );
    }

    return Scaffold(
      backgroundColor: ConductorColors.ivory,
      appBar: widget.editing
          ? AppBar(title: Text(_es ? "Tu cuenta" : "Sua conta"))
          : null,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                "Conductor",
                style: const TextStyle(
                  fontFamily: "Fraunces",
                  fontSize: 32,
                  color: ConductorColors.deep,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _es
                    ? "Crea tu perfil. El idioma, el dialecto y el estado ayudan a Conductor a entenderte."
                    : "Crie seu perfil. O idioma, o dialeto e o estado ajudam o Conductor a entender você.",
                style: const TextStyle(height: 1.45, fontSize: 16),
              ),
              const SizedBox(height: 20),
              Expanded(child: _stepBody()),
              const SizedBox(height: 12),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (_step > 0)
                    TextButton(
                      onPressed: () => setState(() => _step -= 1),
                      child: Text(_es ? "Volver" : "Voltar"),
                    )
                  else
                    const SizedBox.shrink(),
                  FilledButton(
                    onPressed: _step == 3
                        ? _finish
                        : () => setState(() => _step += 1),
                    style: FilledButton.styleFrom(
                      backgroundColor: ConductorColors.sage,
                    ),
                    child: Text(
                      _step == 3
                          ? (_es ? "Entrar a Conductor" : "Entrar no Conductor")
                          : "Continuar",
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _stepBody() {
    switch (_step) {
      case 0:
        return ListView(
          children: [
            Text(
              _es ? "¿Cómo te llamamos?" : "Como podemos chamar você?",
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _name,
              decoration: InputDecoration(
                labelText: _es ? "Nombre" : "Nome",
                filled: true,
                fillColor: ConductorColors.paper,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              _es
                  ? "Este perfil queda en este aparato. Conductor no pide contraseña de RMV, MassHealth ni MyChart."
                  : "Este perfil fica neste aparelho. O Conductor não pede senha do RMV, MassHealth ou MyChart.",
              style: const TextStyle(color: ConductorColors.muted, height: 1.4),
            ),
          ],
        );
      case 1:
        return ListView(
          children: [
            Text(
              _es ? "Idioma" : "Idioma",
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
            ),
            const SizedBox(height: 12),
            _choice("Português", _language == "pt", () {
              setState(() {
                _language = "pt";
                _dialect = "pt-BR";
              });
            }),
            _choice("Español", _language == "es", () {
              setState(() {
                _language = "es";
                _dialect = "es-MX";
              });
            }),
          ],
        );
      case 2:
        return ListView(
          children: [
            Text(
              _es ? "Dialecto o variante" : "Dialeto ou variante",
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
            ),
            const SizedBox(height: 8),
            Text(
              _es
                  ? "Así Conductor entiende mejor tu forma de hablar."
                  : "Assim o Conductor entende melhor o seu jeito de falar.",
            ),
            const SizedBox(height: 12),
            ...ProfileCatalog.dialectsFor(_language).map(
              (item) => _choice(item.label(_language), _dialect == item.id, () {
                setState(() => _dialect = item.id);
              }),
            ),
          ],
        );
      default:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              _es ? "¿En qué estado vives?" : "Em qual estado você mora?",
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
            ),
            const SizedBox(height: 8),
            Text(
              _es
                  ? "El DMV, el seguro y las oficinas cambian según el estado."
                  : "O DMV, o seguro e os órgãos mudam conforme o estado.",
            ),
            const SizedBox(height: 12),
            Expanded(
              child: ListView(
                children: StateDmvs.all
                    .map(
                      (state) => _choice(
                        "${state.name} (${state.code})",
                        _stateCode == state.code,
                        () => setState(() => _stateCode = state.code),
                      ),
                    )
                    .toList(),
              ),
            ),
          ],
        );
    }
  }

  Widget _choice(String label, bool selected, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: selected ? ConductorColors.sage : ConductorColors.paper,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Text(
              label,
              style: TextStyle(
                color: selected ? Colors.white : ConductorColors.ink,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
