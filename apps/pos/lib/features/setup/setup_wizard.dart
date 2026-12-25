import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_domain/nahum_domain.dart';
import 'package:nahum_ui/nahum_ui.dart';

import '../menu_admin/menu_admin_screen.dart';
import '../recovery/recovery.dart';
import '../recovery/recovery_code_form.dart';
import '../register/menu_provider.dart';
import '../settings/settings_providers.dart';
import '../settings/settings_screen.dart';
import '../staff/staff_providers.dart';
import '../staff/staff_screen.dart';
import '../../common/problem.dart';

/// Shows the first-run setup to the owner until it is finished. Everyone
/// else goes straight to [child].
class SetupGate extends ConsumerWidget {
  const SetupGate({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(cafeSettingsProvider);
    final me = ref.watch(currentStaffProvider);
    return settings.when(
      skipLoadingOnRefresh: true,
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, s) => LoadProblem(
        'Could not load settings.',
        error: e,
        stack: s,
        onRetry: () => ref.invalidate(cafeSettingsProvider),
      ),
      data: (s) => !s.setupDone && me?.role == StaffRole.owner
          ? SetupWizard(settings: s)
          : me?.role == StaffRole.owner &&
                (ref.watch(offerCodeProvider).value ?? false)
          ? const RecoveryOffer()
          : child,
    );
  }
}

enum _Step {
  cafe('Your café'),
  code('Recovery code'),
  qr('Payment QR codes'),
  staff('Staff'),
  menu('Menu check');

  const _Step(this.label);
  final String label;
}

/// Five short steps after the password is set: the café's details and
/// VAT, the recovery code, QR codes, staff, and a look at the menu.
class SetupWizard extends ConsumerStatefulWidget {
  const SetupWizard({super.key, required this.settings});

  final CafeSettings settings;

  @override
  ConsumerState<SetupWizard> createState() => _SetupWizardState();
}

class _SetupWizardState extends ConsumerState<SetupWizard> {
  _Step _step = _Step.cafe;

  void _next() => setState(() => _step = _Step.values[_step.index + 1]);

  void _back() => setState(() => _step = _Step.values[_step.index - 1]);

  Future<void> _finish() async {
    final s = await ref.read(cafeSettingsProvider.future);
    await ref
        .read(settingsActionsProvider)
        .save(s.copyWith(setupDone: true), log: false);
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final last = _step == _Step.values.last;
    final body = switch (_step) {
      _Step.cafe => CafeDetailsForm(
        initial: widget.settings,
        submitLabel: 'Save and continue',
        onSubmit: (next) async {
          await ref.read(settingsActionsProvider).save(next, log: false);
          if (mounted) _next();
        },
      ),
      _Step.code =>
        ref.watch(hasRecoveryCodeProvider)
            ? const Text(
                'Your recovery code is set. You can make a new one any time in '
                'Settings.',
              )
            : RecoveryCodeForm(onDone: _next),
      _Step.qr => const PaymentQrSection(),
      _Step.staff => const _StaffStep(),
      _Step.menu => const _MenuStep(),
    };
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: ListView(
          padding: const EdgeInsets.all(NahumSpace.lg),
          children: [
            Text(
              'Setting up  ·  step ${_step.index + 1} of ${_Step.values.length}',
              style: text.labelLarge!.copyWith(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: NahumSpace.xs),
            Text(_step.label, style: text.headlineMedium),
            const SizedBox(height: NahumSpace.sm),
            LinearProgressIndicator(
              value: (_step.index + 1) / _Step.values.length,
              borderRadius: const BorderRadius.all(Radius.circular(4)),
            ),
            const SizedBox(height: NahumSpace.lg),
            body,
            if (_step != _Step.cafe &&
                (_step != _Step.code ||
                    ref.watch(hasRecoveryCodeProvider))) ...[
              const SizedBox(height: NahumSpace.xl),
              Row(
                children: [
                  TextButton(onPressed: _back, child: const Text('Back')),
                  const Spacer(),
                  FilledButton(
                    onPressed: last ? _finish : _next,
                    child: Text(last ? 'Start selling' : 'Continue'),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _StaffStep extends ConsumerWidget {
  const _StaffStep();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final staff = ref.watch(allStaffProvider).value ?? const [];
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Add the people who clock in and out. Everyone uses the same '
          'password. You can skip this and add them later in Staff.',
          style: text.bodyLarge,
        ),
        const SizedBox(height: NahumSpace.md),
        for (final m in staff)
          if (m.id != loginOf(staff)?.id)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(
                child: Text(m.name.characters.first.toUpperCase()),
              ),
              title: Text(m.name),
            ),
        Align(
          alignment: Alignment.centerLeft,
          child: OutlinedButton.icon(
            onPressed: () => showDialog<void>(
              context: context,
              builder: (_) => const StaffDialog(),
            ),
            icon: const Icon(Icons.person_add_alt),
            label: const Text('Add staff'),
          ),
        ),
      ],
    );
  }
}

class _MenuStep extends ConsumerWidget {
  const _MenuStep();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final menu = ref.watch(menuProvider).value;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    if (menu == null) return const LinearProgressIndicator();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'The Café Nahum menu is already in: ${menu.items.length} items in '
          '${menu.categories.length} categories. Check the prices now or '
          'any time from Menu.',
          style: text.bodyLarge,
        ),
        const SizedBox(height: NahumSpace.md),
        for (final c in menu.categories)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Text(
              '${c.name}  ·  ${c.items.length} items',
              style: text.bodyMedium!.copyWith(color: scheme.onSurfaceVariant),
            ),
          ),
        const SizedBox(height: NahumSpace.md),
        Align(
          alignment: Alignment.centerLeft,
          child: OutlinedButton.icon(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const MenuAdminScreen()),
            ),
            icon: const Icon(Icons.restaurant_menu),
            label: const Text('Open the menu'),
          ),
        ),
      ],
    );
  }
}
