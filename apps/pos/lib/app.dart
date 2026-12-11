import 'package:flutter/material.dart';
import 'package:nahum_ui/nahum_ui.dart';

import 'features/register/register_screen.dart';

/// Night Shift turns on automatically from 10 PM until the 5 AM cutoff.
ThemeMode themeModeFor(DateTime now) =>
    now.hour >= 22 || now.hour < 5 ? ThemeMode.dark : ThemeMode.light;

class NahumPosApp extends StatelessWidget {
  const NahumPosApp({super.key, this.now});

  /// Fixed time for tests; the real clock otherwise.
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Café Nahum',
      debugShowCheckedModeBanner: false,
      theme: NahumTheme.paper(),
      darkTheme: NahumTheme.nightShift(),
      themeMode: themeModeFor(now ?? DateTime.now()),
      home: const RegisterScreen(),
    );
  }
}
