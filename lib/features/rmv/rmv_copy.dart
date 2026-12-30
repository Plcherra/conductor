import "../../l10n/strings.dart";

class RmvCopy {
  const RmvCopy._(this._l10n);

  final AppLocalizations _l10n;

  String get prepareRenewal => _l10n.prepareRenewal;
  String get callRmv => _l10n.callRmv;
  String get openMyRmv => _l10n.openMyRmv;
  String get formTitle => _l10n.formTitle;
  String get formIntro => _l10n.formIntro;
  String get privacyNote => _l10n.rmvPrivacyNote;
  String get fullName => _l10n.fullName;
  String get city => _l10n.cityMa;
  String get expires => _l10n.licenseExpires;
  String get hasAccount => _l10n.hasMassgovAccount;
  String get yes => _l10n.yes;
  String get no => _l10n.no;
  String get unsure => _l10n.unsure;
  String get realId => _l10n.wantRealId;
  String get standard => _l10n.keepCurrentLicense;
  String get documents => _l10n.documentsYouHave;
  String get docId => _l10n.docId;
  String get docAddress => _l10n.docAddress;
  String get docLicense => _l10n.docLicense;
  String get savePacket => _l10n.savePacket;
  String get packetTitle => _l10n.packetTitleRmv;
  String get packetIntro => _l10n.packetIntro;
  String get openOfficial => _l10n.openOfficialRmv;
  String get callTitle => _l10n.callTitleRmv;
  String get callIntro => _l10n.callIntroRmv;
  String get practice => _l10n.practiceCall;
  String get dialNow => _l10n.dialNow;
  String get copyNumber => _l10n.copyNumber;
  String get numberCopied => _l10n.numberCopied;
  String get practiceTitle => _l10n.practiceTitle;
  String get rmvSays => _l10n.rmvSays;
  String get youSay => _l10n.youSay;
  String get nextLine => _l10n.nextLine;
  String get practiceDone => _l10n.practiceDone;
  String get cannotOpen => _l10n.cannotOpen;
  String get back => _l10n.back;
  String get continueLabel => _l10n.continueLabel;
  String get prepareAppointment => _l10n.prepareAppointment;

  static RmvCopy of(String language) => RmvCopy._(l10nFor(language));
}
