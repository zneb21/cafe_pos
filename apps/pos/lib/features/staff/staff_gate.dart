import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_domain/nahum_domain.dart';

import '../../common/problem.dart';
import '../backup/restore_flow.dart';
import '../practice/practice.dart';
import '../recovery/forgot_pin_screen.dart';
import '../recovery/recovery.dart';
import '../shell/counter_navigator.dart';
import 'passcode_screen.dart';
import 'staff_providers.dart';

/// The register locks itself after this long without a touch.
const idleLock = Duration(minutes: 5);

/// Shows [child] only once the password is typed. On a new install it
/// first asks for one.
class StaffGate extends ConsumerStatefulWidget {
  const StaffGate({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<StaffGate> createState() => _StaffGateState();
}

class _StaffGateState extends ConsumerState<StaffGate> {
  Timer? _idle;

  @override
  void initState() {
    super.initState();
    // Listen to the whole app, not just the register: touches on a screen
    // opened on top, and typing on a keyboard, also count as being used.
    GestureBinding.instance.pointerRouter.addGlobalRoute(_onPointer);
    HardwareKeyboard.instance.addHandler(_onKey);
  }

  void _onPointer(PointerEvent event) {
    if (event is PointerDownEvent || event is PointerScrollEvent) _touched();
  }

  bool _onKey(KeyEvent event) {
    _touched();
    return false;
  }

  @override
  void dispose() {
    GestureBinding.instance.pointerRouter.removeGlobalRoute(_onPointer);
    HardwareKeyboard.instance.removeHandler(_onKey);
    _idle?.cancel();
    super.dispose();
  }

  void _touched() {
    _idle?.cancel();
    if (ref.read(currentStaffProvider) == null) return;
    _idle = Timer(idleLock, ref.read(currentStaffProvider.notifier).lock);
  }

  @override
  Widget build(BuildContext context) {
    // When someone locks the app, close any screen open on top of the
    // register so the next person starts fresh.
    ref.listen(currentStaffProvider, (before, now) {
      if (now == null) {
        _idle?.cancel();
        backToRegister(context, ref);
      } else {
        _touched();
      }
    });

    final staff = ref.watch(staffListProvider);
    final current = ref.watch(currentStaffProvider);
    return staff.when(
      data: (list) {
        final login = loginOf(list);
        if (login == null) return const _PasswordSetup();
        if (current == null) return _LockScreen(login: login);
        _idle ??= Timer(idleLock, ref.read(currentStaffProvider.notifier).lock);
        return widget.child;
      },
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, s) => Scaffold(
        body: LoadProblem(
          'Could not load the staff.',
          error: e,
          stack: s,
          onRetry: () => ref.invalidate(staffListProvider),
        ),
      ),
    );
  }
}

class _PasswordSetup extends ConsumerWidget {
  const _PasswordSetup();

  @override
  Widget build(BuildContext context, WidgetRef ref) => NewPasscode(
    title: 'Choose a password',
    note: 'Everyone at the café uses it. You can change it in Settings.',
    onChosen: (digits) async {
      final signIn = ref.read(currentStaffProvider.notifier).signIn;
      final login = await ref.read(staffActionsProvider).addLogin(digits);
      await signIn(login, digits);
    },
    left: (
      label: 'Restore a backup',
      onTap: () => pickAndRestore(context, ref),
    ),
  );
}

class _LockScreen extends ConsumerStatefulWidget {
  const _LockScreen({required this.login});

  final StaffMember login;

  @override
  ConsumerState<_LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends ConsumerState<_LockScreen> {
  /// Counts down after too many wrong passwords.
  Duration _wait = Duration.zero;
  Timer? _countdown;

  @override
  void initState() {
    super.initState();
    _resumeWait();
  }

  /// A wait that began before the app was restarted goes on.
  Future<void> _resumeWait() async {
    final wait = await ref
        .read(currentStaffProvider.notifier)
        .waitFor(widget.login);
    if (mounted) _waitFor(wait);
  }

  void _waitFor(Duration wait) {
    _countdown?.cancel();
    setState(() => _wait = wait);
    if (wait == Duration.zero) return;
    _countdown = Timer.periodic(const Duration(seconds: 1), (t) {
      final left = _wait - const Duration(seconds: 1);
      if (left <= Duration.zero) t.cancel();
      setState(() => _wait = left <= Duration.zero ? Duration.zero : left);
    });
  }

  @override
  void dispose() {
    _countdown?.cancel();
    super.dispose();
  }

  Future<String?> _unlock(String digits) async {
    final failure = await ref
        .read(currentStaffProvider.notifier)
        .signIn(widget.login, digits);
    if (failure == null) return null;
    if (mounted) _waitFor(failure.wait);
    return 'That password is not right.';
  }

  @override
  Widget build(BuildContext context) => PasscodeScreen(
    title: 'Enter the password',
    note: ref.watch(practiceProvider).isOn
        ? 'The practice password is $practicePin.'
        : null,
    wait: _wait,
    onDone: _unlock,
    left: ref.watch(hasRecoveryCodeProvider)
        ? (
            label: 'Forgot it?',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => ForgotPinScreen(login: widget.login),
              ),
            ),
          )
        : null,
  );
}
