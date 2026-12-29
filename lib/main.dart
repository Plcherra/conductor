import "package:material_ui/material_ui.dart";

import "app.dart";
import "services/conductor_supabase.dart";

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ConductorSupabase.start();
  runApp(const ConductorApp());
}
