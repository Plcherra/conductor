import "../l10n/strings.dart";

/// Chat chrome strings. Values come from ARB files for the active language.
class UiCopy {
  const UiCopy._(this._l10n);

  final AppLocalizations _l10n;

  String get tagline => _l10n.tagline;
  String get emptyTitle => _l10n.emptyTitle;
  String get emptyBody => _l10n.emptyBody;
  String get composerHint => _l10n.composerHint;
  String get send => _l10n.send;
  String get history => _l10n.history;
  String get newChat => _l10n.newChat;
  String get historyEmpty => _l10n.historyEmpty;
  String get nextSteps => _l10n.nextSteps;
  String get englishScript => _l10n.englishScript;
  String get copyScript => _l10n.copyScript;
  String get copied => _l10n.copied;
  String get voiceSoon => _l10n.voiceSoon;
  String get voice => _l10n.voice;
  String get voiceStop => _l10n.voiceStop;
  String get voiceListening => _l10n.voiceListening;
  String get voicePermissionDenied => _l10n.voicePermissionDenied;
  String get voiceUnavailable => _l10n.voiceUnavailable;
  String get localMode => _l10n.localMode;
  String get connectedMode => _l10n.connectedMode;
  String get errorRetry => _l10n.errorRetry;
  String get thinking => _l10n.thinking;
  String get tryExample => _l10n.tryExample;
  String get saveFailed => _l10n.saveFailed;
  String get syncFailed => _l10n.syncFailed;
  String get retry => _l10n.retry;

  static UiCopy of(String language) => UiCopy._(l10nFor(language));

  static UiCopy get portuguese => of("pt");
  static UiCopy get spanish => of("es");
  static UiCopy get english => of("en");
}
