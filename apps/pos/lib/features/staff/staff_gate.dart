import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_domain/nahum_domain.dart';
import 'package:nahum_ui/nahum_ui.dart';

import '../../common/problem.dart';
import '../backup/restore_flow.dart';
import '../practice/practice.dart';
import '../recovery/forgot_pin_screen.dart';
import '../recovery/recovery.dart';
import 'pin_field.dart';
import 'staff_providers.dart';

/// The register locks itself after this long without a touch.
const idleLock = Duration(minutes: 5);

/// Shows [child] only to someone signed in. On a new install it first
/// sets up the owner.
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
        Navigator.of(context).popUntil((route) => route.isFirst);
      } else {
        _touched();
      }
    });

    final staff = ref.watch(staffListProvider);
    final current = ref.watch(currentStaffProvider);
    return staff.when(
      data: (list) {
        if (list.isEmpty) return const _OwnerSetup();
        if (current == null) return _LockScreen(staff: list);
        _idle ??= Timer(idleLock, ref.read(currentStaffProvider.notifier).lock);
        return widget.child;
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, s) => LoadProblem(
        'Could not load the staff.',
        error: e,
        stack: s,
        onRetry: () => ref.invalidate(staffListProvider),
      ),
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(NahumSpace.lg),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const NahumLogo(height: 72),
              const SizedBox(height: NahumSpace.lg),
              ...children,
            ],
          ),
        ),
      ),
    );
  }
}

class _OwnerSetup extends ConsumerStatefulWidget {
  const _OwnerSetup();

  @override
  ConsumerState<_OwnerSetup> createState() => _OwnerSetupState();
}

class _OwnerSetupState extends ConsumerState<_OwnerSetup> {
  final _name = TextEditingController();
  final _pin = TextEditingController();
  final _again = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _pin.dispose();
    _again.dispose();
    super.dispose();
  }

  bool get _mismatch => _again.text.isNotEmpty && _again.text != _pin.text;

  bool get _valid =>
      _name.text.trim().isNotEmpty &&
      isValidPin(_pin.text) &&
      _pin.text == _again.text;

  Future<void> _create() async {
    if (!_valid || _saving) return;
    setState(() => _saving = true);
    final pin = _pin.text;
    final owner = await ref
        .read(staffActionsProvider)
        .add(_name.text, StaffRole.owner, pin);
    await ref.read(currentStaffProvider.notifier).signIn(owner, pin);
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return _Panel(
      children: [
        Text(
          'Welcome to Café Nahum',
          style: text.headlineMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: NahumSpace.sm),
        Text(
          'First, set up the owner. Your PIN unlocks the register and '
          'the money screens.',
          style: text.bodyLarge,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: NahumSpace.lg),
        TextField(
          controller: _name,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(labelText: 'Your name'),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: NahumSpace.md),
        PinField(
          controller: _pin,
          label: 'PIN (4 to 6 digits)',
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: NahumSpace.md),
        PinField(
          controller: _again,
          label: 'PIN again',
          errorText: _mismatch ? 'The PINs are different.' : null,
          onChanged: (_) => setState(() {}),
          onSubmitted: (_) => _create(),
        ),
        const SizedBox(height: NahumSpace.lg),
        FilledButton(
          onPressed: _valid && !_saving ? _create : null,
          child: const Text('Start using Café Nahum'),
        ),
        const SizedBox(height: NahumSpace.sm),
        TextButton(
          onPressed: _saving ? null : () => pickAndRestore(context, ref),
          child: const Text('Moving here? Restore a backup'),
        ),
      ],
    );
  }
}

class _LockScreen extends ConsumerStatefulWidget {
  const _LockScreen({required this.staff});

  final List<StaffMember> staff;

  @override
  ConsumerState<_LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends ConsumerState<_LockScreen> {
  StaffMember? _who;
  final _pin = TextEditingController();
  String? _error;
  bool _checking = false;

  /// Counts down after too many wrong PINs.
  Duration _wait = Duration.zero;
  Timer? _countdown;

  @override
  void initState() {
    super.initState();
    if (widget.staff.length == 1) _choose(widget.staff.single);
  }

  Future<void> _choose(StaffMember who) async {
    setState(() {
      _who = who;
      _error = null;
      _pin.clear();
    });
    _waitFor(Duration.zero);
    final wait = await ref.read(currentStaffProvider.notifier).waitFor(who);
    if (mounted && _who?.id == who.id) _waitFor(wait);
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

  String get _waitText {
    final m = _wait.inMinutes;
    final s = (_wait.inSeconds % 60).toString().padLeft(2, '0');
    return 'Too many wrong PINs. Try again in $m:$s.';
  }

  @override
  void dispose() {
    _countdown?.cancel();
    _pin.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    final who = _who;
    if (who == null || !isValidPin(_pin.text) || _checking) return;
    if (_wait > Duration.zero) return;
    setState(() => _checking = true);
    final failure = await ref
        .read(currentStaffProvider.notifier)
        .signIn(who, _pin.text);
    if (!mounted || failure == null) return;
    _waitFor(failure.wait);
    setState(() {
      _checking = false;
      _error = 'That PIN is not right. Try again.';
      _pin.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final owners = [
      for (final m in widget.staff)
        if (m.role == StaffRole.owner) m,
    ];
    return _Panel(
      children: [
        Text(
          _who == null ? 'Who\'s on the register?' : 'Hi, ${_who!.name}!',
          style: text.headlineMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: NahumSpace.lg),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: NahumSpace.sm,
          runSpacing: NahumSpace.sm,
          children: [
            for (final m in widget.staff)
              ChoiceChip(
                label: Text(m.name),
                selected: _who?.id == m.id,
                showCheckmark: false,
                onSelected: (_) => _choose(m),
              ),
          ],
        ),
        if (_who != null) ...[
          const SizedBox(height: NahumSpace.lg),
          PinField(
            key: ValueKey(_who!.id),
            controller: _pin,
            label: 'PIN',
            autofocus: true,
            errorText: _wait > Duration.zero ? _waitText : _error,
            onChanged: (_) => setState(() => _error = null),
            onSubmitted: (_) => _signIn(),
          ),
          if (ref.watch(practiceProvider).isOn) ...[
            const SizedBox(height: NahumSpace.sm),
            const Text(
              'The practice PIN is $practicePin.',
              textAlign: TextAlign.center,
            ),
          ],
          const SizedBox(height: NahumSpace.md),
          FilledButton(
            onPressed:
                isValidPin(_pin.text) && !_checking && _wait == Duration.zero
                ? _signIn
                : null,
            child: const Text('Sign in'),
          ),
          if (owners.isNotEmpty && ref.watch(hasRecoveryCodeProvider))
            Padding(
              padding: const EdgeInsets.only(top: NahumSpace.sm),
              child: TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => ForgotPinScreen(owners: owners),
                  ),
                ),
                child: const Text('Forgot your PIN?'),
              ),
            ),
        ],
      ],
    );
  }
}
