import 'package:material_ui/material_ui.dart';

import 'screens/campus_shell.dart';
import 'services/supabase_campus_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SupabaseCampusProvider? backend;
  String? backendInitializationError;
  try {
    backend = await SupabaseCampusProvider.initialize();
  } on Exception catch (error) {
    backendInitializationError = error.toString();
  }
  runApp(
    CampusChartApp(
      backend: backend,
      backendInitializationError: backendInitializationError,
    ),
  );
}

class CampusChartApp extends StatelessWidget {
  const CampusChartApp({
    this.backend,
    this.backendInitializationError,
    super.key,
  });

  final SupabaseCampusProvider? backend;
  final String? backendInitializationError;

  @override
  Widget build(BuildContext context) {
    const brand = Color(0xFF5267E8);
    final colorScheme = ColorScheme.fromSeed(
      seedColor: brand,
      brightness: Brightness.light,
    );

    return MaterialApp(
      title: 'CampusChart',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: colorScheme,
        scaffoldBackgroundColor: const Color(0xFFF7F8FC),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF7F8FC),
          surfaceTintColor: Colors.transparent,
        ),
      ),
      home: CampusShell(
        backend: backend,
        backendInitializationError: backendInitializationError,
      ),
    );
  }
}
