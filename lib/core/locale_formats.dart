import "package:intl/intl.dart";

import "locale_config.dart";

class LocaleFormats {
  const LocaleFormats._();

  static String date(DateTime value, String language) {
    return DateFormat.yMMMMd(LocaleConfig.localeTag(language)).format(value);
  }

  static String time(DateTime value, String language) {
    return DateFormat.jm(LocaleConfig.localeTag(language)).format(value);
  }

  static String number(num value, String language) {
    return NumberFormat.decimalPattern(LocaleConfig.localeTag(language))
        .format(value);
  }
}
