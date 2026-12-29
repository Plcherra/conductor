import "dart:async";

import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:material_ui/material_ui.dart";

import "../../core/theme.dart";
import "../../features/tasks/state_dmvs.dart";
import "../../models/user_profile.dart";
import "../../state/auth_controller.dart";
import "../../state/profile_controller.dart";

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({
    super.key,
    this.editing = false,
    this.embedded = false,
  });

  final bool editing;
  final bool embedded;

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _name = TextEditingController();
  int _step = 0;
  String _language = "pt";
  String _countryCode = "BR";
  String _stateCode = "MA";
  bool _languageChosen = false;
  int _promptIndex = 0;
  bool _promptVisible = true;
  Timer? _cycle;

  static const _prompts = [
    "Choose your language",
    "Escolha seu idioma",
    "Elige tu idioma",
  ];

  @override
  void initState() {
    super.initState();
    final profile = ref.read(profileControllerProvider).profile;
    _name.text = profile.displayName;
    _language = profile.language;
    _countryCode = profile.countryCode;
    _stateCode = profile.stateCode;
    _languageChosen = widget.editing || profile.completed;
    if (widget.editing) _step = 1;
    _cycle = Timer.periodic(const Duration(seconds: 2), (_) {
      if (!mounted || _languageChosen || !_promptVisible) return;
      setState(() => _promptVisible = false);
      Future<void>.delayed(const Duration(milliseconds: 180), () {
        if (!mounted || _languageChosen) return;
        setState(() {
          _promptIndex = (_promptIndex + 1) % _prompts.length;
          _promptVisible = true;
        });
      });
    });
  }

  @override
  void dispose() {
    _cycle?.cancel();
    _name.dispose();
    super.dispose();
  }

  bool get _es => _language == "es";

  Future<void> _finish() async {
    final country = ProfileCatalog.country(_countryCode, language: _language);
    await ref
        .read(profileControllerProvider.notifier)
        .save(
          UserProfile(
            displayName: _name.text.trim(),
            language: _language,
            countryCode: country.code,
            dialect: country.dialect,
            stateCode: _stateCode,
            completed: true,
          ),
        );
    if (widget.editing && !widget.embedded && mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_languageChosen) return _languageGate();

    return Scaffold(
      backgroundColor: ConductorColors.ivory,
      appBar: widget.editing
          ? AppBar(
              automaticallyImplyLeading: !widget.embedded,
              title: Text(_es ? "Tu cuenta" : "Sua conta"),
              actions: [
                if (ref.watch(authControllerProvider).signedIn)
                  TextButton(
                    onPressed: () async {
                      await ref.read(authControllerProvider.notifier).signOut();
                      if (!widget.embedded && context.mounted) {
                        Navigator.of(context).pop();
                      }
                    },
                    child: Text(_es ? "Salir" : "Sair"),
                  ),
              ],
            )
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
                    ? "El idioma, el país y el estado ayudan a Conductor a entenderte."
                    : "O idioma, o país e o estado ajudam o Conductor a entender você.",
                style: const TextStyle(height: 1.45, fontSize: 16),
              ),
              if (ref.watch(authControllerProvider).email != null) ...[
                const SizedBox(height: 8),
                Text(
                  ref.watch(authControllerProvider).email!,
                  style: const TextStyle(color: ConductorColors.muted),
                ),
              ],
              const SizedBox(height: 20),
              Expanded(child: _stepBody()),
              const SizedBox(height: 12),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (_step > 1 || widget.editing)
                    TextButton(
                      onPressed: () {
                        if (_step <= 1 && !widget.editing) {
                          setState(() => _languageChosen = false);
                        } else {
                          setState(() => _step -= 1);
                        }
                      },
                      child: Text(_es ? "Volver" : "Voltar"),
                    )
                  else
                    TextButton(
                      onPressed: () => setState(() => _languageChosen = false),
                      child: Text(_es ? "Idioma" : "Idioma"),
                    ),
                  FilledButton(
                    onPressed: _step == 1 && _name.text.trim().isEmpty
                        ? null
                        : _step == 3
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

  Widget _languageGate() {
    return Scaffold(
      backgroundColor: ConductorColors.ivory,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 36, 24, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                "Conductor",
                style: TextStyle(
                  fontFamily: "Fraunces",
                  fontSize: 36,
                  color: ConductorColors.deep,
                ),
              ),
              const SizedBox(height: 28),
              SizedBox(
                height: 84,
                width: double.infinity,
                child: AnimatedOpacity(
                  opacity: _promptVisible ? 1 : 0,
                  duration: const Duration(milliseconds: 180),
                  child: Text(
                    _prompts[_promptIndex],
                    style: const TextStyle(
                      fontFamily: "Fraunces",
                      fontSize: 32,
                      height: 1.15,
                      color: ConductorColors.deep,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 28),
              _languageButton("Português", "pt", "BR"),
              _languageButton("Español", "es", "MX"),
              const Spacer(),
              const Text(
                "Português  ·  Español",
                textAlign: TextAlign.center,
                style: TextStyle(color: ConductorColors.muted),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _languageButton(String label, String language, String country) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: ConductorColors.paper,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () {
            setState(() {
              _language = language;
              _countryCode = country;
              _languageChosen = true;
              _step = 1;
            });
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: ConductorColors.ink,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _stepBody() {
    switch (_step) {
      case 1:
        return ListView(
          children: [
            Text(
              _es ? "¿Cómo te llamamos?" : "Como podemos chamar você?",
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _name,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: _es ? "Nombre" : "Nome",
                filled: true,
                fillColor: ConductorColors.paper,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              _es
                  ? "Este perfil queda en tu cuenta de Conductor. Conductor no pide la contraseña de otros sitios."
                  : "Este perfil fica na sua conta do Conductor. O Conductor não pede a senha de outros sites.",
              style: const TextStyle(color: ConductorColors.muted, height: 1.4),
            ),
          ],
        );
      case 2:
        return ListView(
          children: [
            Text(
              _es ? "¿De qué país eres?" : "De qual país você é?",
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
            ),
            const SizedBox(height: 8),
            Text(
              _es
                  ? "El país ayuda a Conductor a entender tu forma de hablar."
                  : "O país ajuda o Conductor a entender o seu jeito de falar.",
            ),
            const SizedBox(height: 12),
            ...ProfileCatalog.countriesFor(_language).map(
              (item) => _choice(
                item.label(_language),
                _countryCode == item.code,
                () => setState(() => _countryCode = item.code),
              ),
            ),
          ],
        );
      default:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              _es
                  ? "¿En qué estado de EE. UU. vives?"
                  : "Em qual estado dos EUA você mora?",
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
