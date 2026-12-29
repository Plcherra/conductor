import "dart:async";

import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:material_ui/material_ui.dart";

import "../../core/locale_config.dart";
import "../../core/theme.dart";
import "../../features/tasks/state_dmvs.dart";
import "../../l10n/strings.dart";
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

  @override
  void initState() {
    super.initState();
    final profile = ref.read(profileControllerProvider).profile;
    _name.text = profile.displayName;
    _language = LocaleConfig.normalize(profile.language);
    _countryCode = profile.countryCode;
    _stateCode = profile.stateCode;
    _languageChosen =
        widget.editing || profile.completed || profile.languageChosen;
    if (widget.editing) _step = 1;
    _cycle = Timer.periodic(const Duration(seconds: 2), (_) {
      if (!mounted || _languageChosen || !_promptVisible) return;
      setState(() => _promptVisible = false);
      Future<void>.delayed(const Duration(milliseconds: 180), () {
        if (!mounted || _languageChosen) return;
        setState(() {
          _promptIndex = (_promptIndex + 1) % LocaleConfig.languages.length;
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

  Future<void> _chooseLanguage(AppLanguage language) async {
    await ref.read(profileControllerProvider.notifier).setLanguage(language.code);
    if (!mounted) return;
    setState(() {
      _language = language.code;
      _countryCode = language.defaultCountryCode;
      _languageChosen = true;
      _step = 1;
    });
  }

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
            languageChosen: true,
          ),
        );
    if (widget.editing && !widget.embedded && mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = l10nFor(_languageChosen ? _language : "en");
    if (!_languageChosen) return _languageGate();

    return Scaffold(
      backgroundColor: ElpisColors.ivory,
      appBar: widget.editing
          ? AppBar(
              automaticallyImplyLeading: !widget.embedded,
              title: Text(l10n.yourAccount),
              actions: [
                if (ref.watch(authControllerProvider).signedIn)
                  TextButton(
                    onPressed: () async {
                      await ref.read(authControllerProvider.notifier).signOut();
                      if (!widget.embedded && context.mounted) {
                        Navigator.of(context).pop();
                      }
                    },
                    child: Text(l10n.signOut),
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
                l10n.appName,
                style: const TextStyle(
                  fontFamily: "Fraunces",
                  fontSize: 32,
                  color: ElpisColors.deep,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.onboardingIntro,
                style: const TextStyle(height: 1.45, fontSize: 16),
              ),
              if (ref.watch(authControllerProvider).email != null) ...[
                const SizedBox(height: 8),
                Text(
                  ref.watch(authControllerProvider).email!,
                  style: const TextStyle(color: ElpisColors.muted),
                ),
              ],
              const SizedBox(height: 20),
              Expanded(child: _stepBody(l10n)),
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
                      child: Text(l10n.back),
                    )
                  else
                    TextButton(
                      onPressed: () => setState(() => _languageChosen = false),
                      child: Text(l10n.language),
                    ),
                  FilledButton(
                    onPressed: _step == 1 && _name.text.trim().isEmpty
                        ? null
                        : _step == 3
                        ? _finish
                        : () => setState(() => _step += 1),
                    style: FilledButton.styleFrom(
                      backgroundColor: ElpisColors.sage,
                    ),
                    child: Text(
                      _step == 3 ? l10n.enterElpis : l10n.continueLabel,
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
    final prompt = LocaleConfig.languages[_promptIndex].choosePrompt;
    return Scaffold(
      backgroundColor: ElpisColors.ivory,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 36, 24, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                "Elpis",
                style: TextStyle(
                  fontFamily: "Fraunces",
                  fontSize: 36,
                  color: ElpisColors.deep,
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
                    prompt,
                    style: const TextStyle(
                      fontFamily: "Fraunces",
                      fontSize: 32,
                      height: 1.15,
                      color: ElpisColors.deep,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 28),
              for (final language in LocaleConfig.languages)
                _languageButton(language),
              const Spacer(),
              Text(
                LocaleConfig.languages
                    .map((item) => item.nativeName)
                    .join("  ·  "),
                textAlign: TextAlign.center,
                style: const TextStyle(color: ElpisColors.muted),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _languageButton(AppLanguage language) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: ElpisColors.paper,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => _chooseLanguage(language),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
            child: Text(
              language.nativeName,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: ElpisColors.ink,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _stepBody(AppLocalizations l10n) {
    switch (_step) {
      case 1:
        return ListView(
          children: [
            Text(
              l10n.whatName,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _name,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: l10n.nameLabel,
                filled: true,
                fillColor: ElpisColors.paper,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              l10n.profileStaysPrivate,
              style: const TextStyle(color: ElpisColors.muted, height: 1.4),
            ),
          ],
        );
      case 2:
        return ListView(
          children: [
            Text(
              l10n.whichCountry,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
            ),
            const SizedBox(height: 8),
            Text(l10n.countryHelps),
            const SizedBox(height: 12),
            ...ProfileCatalog.countriesFor(_language).map(
              (item) => _choice(
                countryLabel(l10n, item.code),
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
              l10n.whichState,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
            ),
            const SizedBox(height: 8),
            Text(l10n.stateHelps),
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
        color: selected ? ElpisColors.sage : ElpisColors.paper,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Text(
              label,
              style: TextStyle(
                color: selected ? Colors.white : ElpisColors.ink,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
