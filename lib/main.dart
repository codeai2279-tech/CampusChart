import 'package:material_ui/material_ui.dart';

import 'screens/campus_shell.dart';

void main() {
  runApp(const CampusChartApp());
}

class CampusChartApp extends StatelessWidget {
  const CampusChartApp({super.key});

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
      home: const CampusShell(),
    );
  }
}
