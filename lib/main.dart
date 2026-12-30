import "package:intl/date_symbol_data_local.dart";
import "package:material_ui/material_ui.dart";

import "app.dart";
import "core/locale_config.dart";
import "services/auth_callback.dart";
import "services/elpis_supabase.dart";

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  for (final language in LocaleConfig.languages) {
    await initializeDateFormatting(LocaleConfig.localeTag(language.code));
  }
  AuthCallback.capture();
  await ElpisSupabase.start();
  runApp(const ElpisApp());
}
