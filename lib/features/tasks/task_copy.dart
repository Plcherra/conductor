import "../../l10n/strings.dart";

class TaskCopy {
  const TaskCopy._(this._l10n);

  final AppLocalizations _l10n;

  String get prepare => _l10n.prepareRequest;
  String get call => _l10n.call;
  String get openOfficial => _l10n.openOfficialSite;
  String get chooseState => _l10n.chooseState;
  String get privacyNote => _l10n.taskPrivacyNote;
  String get fullName => _l10n.fullName;
  String get city => _l10n.city;
  String get detail => _l10n.whatToResolve;
  String get savePacket => _l10n.savePacket;
  String get packetTitle => _l10n.packetTitle;
  String get packetIntro => _l10n.packetIntro;
  String get cannotOpen => _l10n.cannotOpen;
  String get back => _l10n.back;
  String get practice => _l10n.practiceCall;
  String get dialNow => _l10n.dialNow;
  String get copyNumber => _l10n.copyNumber;
  String get numberCopied => _l10n.numberCopied;
  String get practiceTitle => _l10n.practiceTitle;
  String get theySay => _l10n.theySay;
  String get youSay => _l10n.youSay;
  String get nextLine => _l10n.nextLine;
  String get practiceDone => _l10n.practiceDone;
  String get searchStates => _l10n.searchStates;
  String get noPhone => _l10n.noPhone;

  static TaskCopy of(String language) => TaskCopy._(l10nFor(language));
}
