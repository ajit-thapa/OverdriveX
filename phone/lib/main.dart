import 'package:material_ui/material_ui.dart';

import 'connect_screen.dart';

void main() => runApp(const OverdriveApp());

class OverdriveApp extends StatelessWidget {
  const OverdriveApp({super.key, this.home = const ConnectScreen()});

  final Widget home;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Overdrive',
    theme: _theme(Brightness.light),
    darkTheme: _theme(Brightness.dark),
    home: home,
  );

  static ThemeData _theme(Brightness brightness) => ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFF0B6E5F),
      brightness: brightness,
    ),
  );
}
