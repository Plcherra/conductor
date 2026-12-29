import "package:material_ui/material_ui.dart";

import "app.dart";
import "services/elpis_supabase.dart";

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ElpisSupabase.start();
  runApp(const ElpisApp());
}
