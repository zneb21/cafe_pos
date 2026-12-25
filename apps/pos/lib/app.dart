import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_ui/nahum_ui.dart';

import 'data/device_prefs.dart';
import 'features/practice/practice.dart';
import 'features/register/register_screen.dart';

/// Night Shift turns on automatically from 10 PM until the 5 AM cutoff.
ThemeMode themeModeFor(DateTime now) =>
    now.hour >= 22 || now.hour < 5 ? ThemeMode.dark : ThemeMode.light;

class NahumPosApp extends ConsumerStatefulWidget {
  const NahumPosApp({super.key, this.now});

  /// Fixed time for tests; the real clock otherwise.
  final DateTime Function()? now;

  @override
  ConsumerState<NahumPosApp> createState() => _NahumPosAppState();
}

class _NahumPosAppState extends ConsumerState<NahumPosApp>
    with WidgetsBindingObserver {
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
    final look = ref.watch(lookChoiceProvider);
    return MaterialApp(
      title: 'Café Nahum',
      debugShowCheckedModeBanner: false,
      theme: look == LookChoice.contrast
          ? NahumTheme.highContrast()
          : NahumTheme.paper(),
      darkTheme: NahumTheme.nightShift(),
      themeMode: switch (look) {
        LookChoice.auto => _mode,
        LookChoice.night => ThemeMode.dark,
        LookChoice.day || LookChoice.contrast => ThemeMode.light,
      },
      highContrastTheme: NahumTheme.highContrast(),
      home: const RegisterScreen(),
      // On a wide screen a message floats over the menu, never over the
      // Pay buttons on the right.
      builder: (context, child) {
        final width = MediaQuery.sizeOf(context).width;
        if (width < 960) return PracticeBanner(child: child!);
        final theme = Theme.of(context);
        return Theme(
          data: theme.copyWith(
            snackBarTheme: theme.snackBarTheme.copyWith(
              behavior: SnackBarBehavior.floating,
              width: (width - 800).clamp(300, 440),
            ),
          ),
          child: PracticeBanner(child: child!),
        );
      },
    );
  }
}
