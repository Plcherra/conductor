import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:material_ui/material_ui.dart";
import "package:shared_preferences/shared_preferences.dart";

import "../../core/legal_links.dart";
import "../../core/theme.dart";
import "../../services/local_keys.dart";
import "../../state/auth_controller.dart";

class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key});

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  String _language = "pt";
  String _mode = "create";
  bool _busy = false;
  String? _message;
  bool _error = false;

  bool get _es => _language == "es";

  @override
  void initState() {
    super.initState();
    _restoreLanguage();
  }

  Future<void> _restoreLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(LocalKeys.language);
    if (!mounted || saved == null) return;
    setState(() => _language = saved == "es" ? "es" : "pt");
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final email = _email.text.trim();
    final password = _password.text;
    if (email.isEmpty || !email.contains("@")) {
      setState(() {
        _error = true;
        _message = _es
            ? "Escribe un correo válido."
            : "Digite um e-mail válido.";
      });
      return;
    }
    if (_mode != "reset" && password.length < 8) {
      setState(() {
        _error = true;
        _message = _es
            ? "La contraseña necesita al menos 8 caracteres."
            : "A senha precisa de pelo menos 8 caracteres.";
      });
      return;
    }
    if (_mode == "create" && password != _confirm.text) {
      setState(() {
        _error = true;
        _message = _es
            ? "Las contraseñas no coinciden."
            : "As senhas não conferem.";
      });
      return;
    }

    setState(() {
      _busy = true;
      _message = null;
    });
    final auth = ref.read(authControllerProvider.notifier);
    final result = switch (_mode) {
      "signin" => await auth.signIn(email, password),
      "reset" => await auth.sendPasswordReset(email),
      "recover" => await auth.updatePassword(password),
      _ => await auth.signUp(email, password),
    };
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = !result.ok;
      if (result.needsEmailConfirmation) {
        _message = _es
            ? "Revisa tu correo para confirmar la cuenta y luego entra."
            : "Confira o e-mail para confirmar a conta e depois entre.";
        _mode = "signin";
      } else if (result.ok && _mode == "reset") {
        _message = _es
            ? "Si esa cuenta existe, enviamos un enlace para crear una nueva contraseña."
            : "Se essa conta existir, enviamos um link para criar uma nova senha.";
      } else if (!result.ok) {
        _message = _friendlyError(result.message);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authControllerProvider);
    final recovering = auth.recoveringPassword;
    final mode = recovering ? "recover" : _mode;

    return Scaffold(
      backgroundColor: ElpisColors.ivory,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
          children: [
            const Text(
              "Elpis",
              style: TextStyle(
                fontFamily: "Fraunces",
                fontSize: 34,
                color: ElpisColors.deep,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              _subtitle(mode),
              style: const TextStyle(height: 1.45, fontSize: 16),
            ),
            const SizedBox(height: 18),
            Wrap(
              spacing: 8,
              children: [
                ChoiceChip(
                  label: const Text("Português"),
                  selected: _language == "pt",
                  onSelected: (_) => _setLanguage("pt"),
                ),
                ChoiceChip(
                  label: const Text("Español"),
                  selected: _language == "es",
                  onSelected: (_) => _setLanguage("es"),
                ),
              ],
            ),
            const SizedBox(height: 18),
            if (!recovering) ...[
              Row(
                children: [
                  Expanded(
                    child: _modeButton(
                      _es ? "Crear cuenta" : "Criar conta",
                      mode == "create",
                      () => setState(() {
                        _mode = "create";
                        _message = null;
                      }),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _modeButton(
                      "Entrar",
                      mode != "create",
                      () => setState(() {
                        _mode = "signin";
                        _message = null;
                      }),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
            ],
            if (mode != "recover")
              TextField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                decoration: InputDecoration(
                  labelText: _es ? "Correo" : "E-mail",
                  filled: true,
                  fillColor: ElpisColors.paper,
                ),
              ),
            if (mode != "reset") ...[
              const SizedBox(height: 12),
              TextField(
                controller: _password,
                obscureText: true,
                autofillHints: [
                  mode == "create"
                      ? AutofillHints.newPassword
                      : AutofillHints.password,
                ],
                decoration: InputDecoration(
                  labelText: _es ? "Contraseña" : "Senha",
                  filled: true,
                  fillColor: ElpisColors.paper,
                ),
              ),
            ],
            if (mode == "create") ...[
              const SizedBox(height: 12),
              TextField(
                controller: _confirm,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: _es ? "Confirmar contraseña" : "Confirmar senha",
                  filled: true,
                  fillColor: ElpisColors.paper,
                ),
              ),
            ],
            if (_message != null) ...[
              const SizedBox(height: 12),
              Text(
                _message!,
                style: TextStyle(
                  color: _error ? ElpisColors.clay : ElpisColors.sage,
                  height: 1.4,
                ),
              ),
            ],
            const SizedBox(height: 18),
            FilledButton(
              onPressed: _busy ? null : _submit,
              style: FilledButton.styleFrom(
                backgroundColor: ElpisColors.sage,
              ),
              child: Text(
                _busy
                    ? (_es ? "Espera..." : "Aguarde...")
                    : mode == "create"
                    ? (_es ? "Crear cuenta" : "Criar conta")
                    : mode == "reset"
                    ? (_es ? "Enviar enlace" : "Enviar link")
                    : mode == "recover"
                    ? (_es ? "Guardar contraseña" : "Salvar senha")
                    : (_es ? "Entrar" : "Entrar"),
              ),
            ),
            if (!recovering && mode != "reset")
              TextButton(
                onPressed: () => setState(() {
                  _mode = "reset";
                  _message = null;
                }),
                child: Text(
                  _es ? "Olvidé mi contraseña" : "Esqueci minha senha",
                ),
              ),
            const SizedBox(height: 8),
            Text(
              _es
                  ? "Elpis guarda la contraseña de esta cuenta. Nunca pide la contraseña del RMV, MyChart, MassHealth ni del correo."
                  : "O Elpis guarda a senha desta conta. Ele nunca pede a senha do RMV, do MyChart, do MassHealth nem do e-mail.",
              style: const TextStyle(color: ElpisColors.muted, height: 1.4),
            ),
            const SizedBox(height: 8),
            LegalLinks(language: _language),
          ],
        ),
      ),
    );
  }

  String _subtitle(String mode) {
    if (mode == "recover") {
      return _es ? "Crea una nueva contraseña." : "Crie uma nova senha.";
    }
    if (mode == "reset") {
      return _es
          ? "Escribe tu correo y te enviamos un enlace para crear una nueva contraseña."
          : "Digite seu e-mail e enviamos um link para criar uma nova senha.";
    }
    if (mode == "signin") {
      return _es
          ? "Entra con tu cuenta. Tus conversaciones y tu perfil quedan solo para ti."
          : "Entre com a sua conta. Suas conversas e o seu perfil ficam só com você.";
    }
    return _es
        ? "Crea tu cuenta. Tus conversaciones y tu perfil quedan solo para ti."
        : "Crie sua conta. Suas conversas e o seu perfil ficam só com você.";
  }

  String _friendlyError(String? message) {
    final text = (message ?? "").toLowerCase();
    if (text.contains("invalid login")) {
      return _es
          ? "Correo o contraseña incorrectos."
          : "E-mail ou senha incorretos.";
    }
    if (text.contains("rate limit")) {
      return _es
          ? "Hubo demasiados intentos. Espera un momento y vuelve a probar."
          : "Houve tentativas demais. Espere um momento e tente de novo.";
    }
    if (text.contains("not confirmed") ||
        text.contains("email not confirmed")) {
      return _es
          ? "Confirma el correo antes de entrar."
          : "Confirme o e-mail antes de entrar.";
    }
    if (text.contains("already registered") ||
        text.contains("already been registered")) {
      return _es
          ? "Ese correo ya tiene una cuenta. Entra con ella."
          : "Esse e-mail já tem uma conta. Entre com ela.";
    }
    if (text.contains("invalid") && text.contains("email")) {
      return _es ? "Escribe un correo válido." : "Digite um e-mail válido.";
    }
    return message ??
        (_es
            ? "No se pudo completar. Inténtalo de nuevo."
            : "Não foi possível concluir. Tente de novo.");
  }

  Widget _modeButton(String label, bool selected, VoidCallback onTap) {
    return Material(
      color: selected ? ElpisColors.sage : ElpisColors.paper,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: selected ? Colors.white : ElpisColors.ink,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _setLanguage(String language) async {
    setState(() => _language = language);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(LocalKeys.language, language);
  }
}
