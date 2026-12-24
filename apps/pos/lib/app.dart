import 'dart:async';

import 'package:flutter/material.dart';
import 'package:nahum_ui/nahum_ui.dart';

import 'features/register/register_screen.dart';

/// Night Shift turns on automatically from 10 PM until the 5 AM cutoff.
ThemeMode themeModeFor(DateTime now) =>
    now.hour >= 22 || now.hour < 5 ? ThemeMode.dark : ThemeMode.light;

class NahumPosApp extends StatefulWidget {
  const NahumPosApp({super.key, this.now});

  /// Fixed time for tests; the real clock otherwise.
  final DateTime Function()? now;

  @override
  State<NahumPosApp> createState() => _NahumPosAppState();
}

class _NahumPosAppState extends State<NahumPosApp> with WidgetsBindingObserver {
  late ThemeMode _mode = _current;
  late final Timer _tick;

  ThemeMode get _current => themeModeFor((widget.now ?? DateTime.now)());

  void _check() {
    if (_mode != _current) setState(() => _mode = _current);
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // The register stays on all day, so the change has to happen live.
    _tick = Timer.periodic(const Duration(minutes: 1), (_) => _check());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _tick.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _check();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Café Nahum',
      debugShowCheckedModeBanner: false,
      theme: NahumTheme.paper(),
      darkTheme: NahumTheme.nightShift(),
      themeMode: _mode,
      home: const RegisterScreen(),
    );
  }
}
