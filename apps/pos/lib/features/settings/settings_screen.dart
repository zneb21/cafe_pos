import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_domain/nahum_domain.dart';
import 'package:nahum_ui/nahum_ui.dart';

import '../../data/device_prefs.dart';
import '../../data/file_access.dart';
import '../../data/problem_log.dart';
import '../../version.dart';
import '../practice/practice.dart';
import '../recovery/recovery.dart';
import '../recovery/recovery_code_form.dart';
import 'password_section.dart';
import 'service_sections.dart';
import 'settings_providers.dart';
import '../../common/problem.dart';

/// The café's details, VAT status and payment QR codes.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(cafeSettingsProvider);
    return NahumPage(
      appBar: AppBar(title: const Text('Settings')),
      body: settings.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => LoadProblem(
          'Could not load settings.',
          error: e,
          stack: s,
          onRetry: () => ref.invalidate(cafeSettingsProvider),
        ),
        data: (s) => Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: ListView(
              padding: const EdgeInsets.all(NahumSpace.md),
              children: [
                PaperCard(
                  child: CafeDetailsForm(
                    initial: s,
                    submitLabel: 'Save details',
                    onSubmit: (next) async {
                      // The switches below may have changed meanwhile.
                      final now = await ref.read(cafeSettingsProvider.future);
                      await ref
                          .read(settingsActionsProvider)
                          .save(
                            now.copyWith(
                              name: next.name,
                              address: next.address,
                              tin: () => next.tin,
                              vatStatus: next.vatStatus,
                            ),
                          );
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Details saved.')),
                        );
                      }
                    },
                  ),
                ),
                const SizedBox(height: NahumSpace.md),
                // The practice password is always the same.
                if (!ref.watch(practiceProvider).isOn) ...const [
                  PaperCard(child: PasswordSection()),
                  SizedBox(height: NahumSpace.md),
                ],
                const PaperCard(child: _LookSection()),
                const SizedBox(height: NahumSpace.md),
                const PaperCard(child: PaymentQrSection()),
                const SizedBox(height: NahumSpace.md),
                PaperCard(child: RegularsSection(settings: s)),
                const SizedBox(height: NahumSpace.md),
                PaperCard(child: DeliverySection(settings: s)),
                const SizedBox(height: NahumSpace.md),
                if (!ref.watch(practiceProvider).isOn)
                  const PaperCard(child: _SafetySection()),
                const SizedBox(height: NahumSpace.md),
                Text(
                  'Café Nahum $appVersion. Works without the internet; '
                  'everything stays on this device.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Day, Night Shift or high contrast, for this device only.
class _LookSection extends ConsumerWidget {
  const _LookSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final look = ref.watch(lookChoiceProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Look', style: text.titleLarge),
        const SizedBox(height: NahumSpace.xs),
        Text(look.explained, style: text.bodyMedium),
        const SizedBox(height: NahumSpace.sm),
        Wrap(
          spacing: NahumSpace.sm,
          runSpacing: NahumSpace.xs,
          children: [
            for (final l in LookChoice.values)
              ChoiceChip(
                label: Text(l.label),
                selected: l == look,
                showCheckmark: false,
                onSelected: (_) => ref.read(lookChoiceProvider.notifier).set(l),
              ),
          ],
        ),
      ],
    );
  }
}

/// The recovery code, and the problem log for whoever looks after the app.
class _SafetySection extends ConsumerWidget {
  const _SafetySection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final muted = text.bodyMedium!.copyWith(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );
    final has = ref.watch(hasRecoveryCodeProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Recovery code', style: text.titleLarge),
        const SizedBox(height: NahumSpace.xs),
        Text(
          has
              ? 'Set. If the paper is lost or someone else saw it, make a new '
                    'one.'
              : 'Not set. Without one, a forgotten password cannot be reset '
                    'and backups are not locked.',
          style: muted,
        ),
        const SizedBox(height: NahumSpace.sm),
        OutlinedButton(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => const NewRecoveryCodeScreen(),
            ),
          ),
          child: Text(has ? 'Make a new code' : 'Make a recovery code'),
        ),
        const SizedBox(height: NahumSpace.xl),
        Text('If something goes wrong', style: text.titleLarge),
        const SizedBox(height: NahumSpace.xs),
        Text(
          'The app keeps a list of its own errors on this device, without '
          'customer or payment details. Save it to show whoever helps you.',
          style: muted,
        ),
        const SizedBox(height: NahumSpace.sm),
        OutlinedButton(
          onPressed: () async {
            final messenger = ScaffoldMessenger.of(context);
            final log = await ProblemLog.read();
            if (log.isEmpty) {
              messenger.showSnackBar(
                const SnackBar(content: Text('No problems recorded.')),
              );
              return;
            }
            await ref
                .read(fileAccessProvider)
                .save(
                  'cafe-nahum-problems.txt',
                  utf8.encode(log),
                  mimeType: 'text/plain',
                );
          },
          child: const Text('Save the problem list'),
        ),
      ],
    );
  }
}

/// Name, address, TIN and VAT status. Used here and in first-run setup.
class CafeDetailsForm extends StatefulWidget {
  const CafeDetailsForm({
    super.key,
    required this.initial,
    required this.onSubmit,
    required this.submitLabel,
  });

  final CafeSettings initial;
  final Future<void> Function(CafeSettings) onSubmit;
  final String submitLabel;

  @override
  State<CafeDetailsForm> createState() => _CafeDetailsFormState();
}

class _CafeDetailsFormState extends State<CafeDetailsForm> {
  late final _name = TextEditingController(text: widget.initial.name);
  late final _address = TextEditingController(text: widget.initial.address);
  late final _tin = TextEditingController(text: widget.initial.tin);
  late VatStatus _vat = widget.initial.vatStatus;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _address.dispose();
    _tin.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _saving = true);
    final tin = _tin.text.trim();
    await widget.onSubmit(
      widget.initial.copyWith(
        name: _name.text.trim(),
        address: _address.text.trim(),
        tin: () => tin.isEmpty ? null : tin,
        vatStatus: _vat,
      ),
    );
    if (mounted) setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    const gap = SizedBox(height: NahumSpace.md);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Café details', style: text.titleLarge),
        const SizedBox(height: NahumSpace.xs),
        Text(
          'Shown on the receipt helper, to copy into the booklet.',
          style: text.bodyMedium!.copyWith(color: scheme.onSurfaceVariant),
        ),
        gap,
        TextField(
          controller: _name,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(labelText: 'Café name'),
          onChanged: (_) => setState(() {}),
        ),
        gap,
        TextField(
          controller: _address,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(labelText: 'Address'),
        ),
        gap,
        TextField(
          controller: _tin,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'TIN (optional)',
            hintText: '000-000-000-00000',
          ),
        ),
        gap,
        Text('VAT', style: text.titleMedium),
        const SizedBox(height: NahumSpace.sm),
        SegmentedButton<VatStatus>(
          segments: const [
            ButtonSegment(
              value: VatStatus.vatRegistered,
              label: Text('VAT-registered'),
            ),
            ButtonSegment(value: VatStatus.nonVat, label: Text('Non-VAT')),
          ],
          selected: {_vat},
          onSelectionChanged: (v) => setState(() => _vat = v.single),
        ),
        const SizedBox(height: NahumSpace.xs),
        Text(
          _vat == VatStatus.vatRegistered
              ? 'Prices include 12% VAT. Senior and PWD sales are VAT-exempt.'
              : 'No VAT is shown. Senior and PWD discounts are 20% of the price.',
          style: text.bodyMedium!.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: NahumSpace.xs),
        Text(
          'A change applies to new orders; past receipts keep their VAT.',
          style: text.bodyMedium!.copyWith(color: scheme.onSurfaceVariant),
        ),
        gap,
        Align(
          alignment: Alignment.centerRight,
          child: FilledButton(
            onPressed: _name.text.trim().isEmpty || _saving ? null : _submit,
            child: Text(widget.submitLabel),
          ),
        ),
      ],
    );
  }
}

/// The café's own GCash and Maya QR codes, to show customers at payment.
class PaymentQrSection extends ConsumerWidget {
  const PaymentQrSection({super.key});

  static const methods = [PaymentMethod.gcash, PaymentMethod.maya];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final qrs = ref.watch(paymentQrsProvider).value ?? const {};
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Payment QR codes', style: text.titleLarge),
        const SizedBox(height: NahumSpace.xs),
        Text(
          'Add a picture of each QR code. The pay screen shows it so '
          'customers can scan from the counter.',
          style: text.bodyMedium!.copyWith(color: scheme.onSurfaceVariant),
        ),
        for (final m in methods)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: SizedBox.square(
              dimension: 56,
              child: qrs[m.id] == null
                  ? Icon(Icons.qr_code_2, color: scheme.outline, size: 40)
                  : Image.memory(qrs[m.id]!, fit: BoxFit.contain),
            ),
            title: Text(m.name),
            subtitle: Text(qrs[m.id] == null ? 'No QR code yet' : 'Added'),
            trailing: Wrap(
              spacing: NahumSpace.xs,
              children: [
                if (qrs[m.id] != null)
                  IconButton(
                    tooltip: 'Remove the ${m.name} QR code',
                    onPressed: () =>
                        ref.read(settingsActionsProvider).setQr(m.id, null),
                    icon: const Icon(Icons.delete_outline),
                  ),
                OutlinedButton(
                  onPressed: () async {
                    final file = await ref
                        .read(fileAccessProvider)
                        .open(extensions: const ['png', 'jpg', 'jpeg']);
                    if (file != null) {
                      await ref
                          .read(settingsActionsProvider)
                          .setQr(m.id, file.bytes);
                    }
                  },
                  child: Text(
                    qrs[m.id] == null ? 'Add ${m.name} QR' : 'Change',
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
