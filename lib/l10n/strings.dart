import "../core/locale_config.dart";
import "app_localizations.dart";

export "app_localizations.dart";

AppLocalizations l10nFor(String? language) {
  return lookupAppLocalizations(LocaleConfig.localeFor(language));
}

String countryLabel(AppLocalizations l10n, String code) {
  switch (code.toUpperCase()) {
    case "BR":
      return l10n.countryBR;
    case "PT":
      return l10n.countryPT;
    case "CV":
      return l10n.countryCV;
    case "AO":
      return l10n.countryAO;
    case "US":
      return l10n.countryUS;
    case "MX":
      return l10n.countryMX;
    case "PR":
      return l10n.countryPR;
    case "DO":
      return l10n.countryDO;
    case "SV":
      return l10n.countrySV;
    case "GT":
      return l10n.countryGT;
    case "CO":
      return l10n.countryCO;
    case "CU":
      return l10n.countryCU;
    case "ES":
      return l10n.countryES;
    default:
      return code.toUpperCase();
  }
}
