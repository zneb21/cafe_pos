import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_domain/nahum_domain.dart';
import 'package:nahum_ui/nahum_ui.dart';

import '../../../data/providers.dart';
import '../../settings/settings_providers.dart';
import '../../customers/customer_providers.dart';
import '../payment.dart';
import 'held_picker.dart';

/// Opens the payment sheet for [due]. Returns null if cancelled.
///
/// A [deposit] is used first, then store credit of [customerId] or a
/// voucher if the cashier picks them. [forLater] takes money that is not
/// for an order yet: it cannot be paid with other held money. [photos]
/// offers to keep a picture of the customer's receipt.
Future<PaymentResult?> showPaySheet(
  BuildContext context, {
  required Money due,
  List<PaymentMethod> methods = PaymentMethod.defaults,
  String? customerId,
  HeldAccount? deposit,
  bool forLater = false,
  bool photos = true,
}) {
  return showModalBottomSheet<PaymentResult>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    constraints: const BoxConstraints(maxWidth: 560),
    builder: (_) => _PaySheet(
      due: due,
      methods: methods,
      customerId: customerId,
      deposit: deposit,
      forLater: forLater,
      photos: photos && !forLater,
    ),
  );
}

class _PaySheet extends ConsumerStatefulWidget {
  const _PaySheet({
    required this.due,
    required this.methods,
    required this.customerId,
    required this.deposit,
    required this.forLater,
    required this.photos,
  });

  final Money due;
  final List<PaymentMethod> methods;
  final String? customerId;
  final HeldAccount? deposit;
  final bool forLater;
  final bool photos;

  @override
  ConsumerState<_PaySheet> createState() => _PaySheetState();
}

class _PaySheetState extends ConsumerState<_PaySheet> {
  late PaymentMethod _method = widget.methods.first;
  late final List<({HeldAccount account, Money amount})> _held = [
    if (widget.deposit case final d? when d.balance > Money.zero)
      _share(d, widget.due),
  ];
  late Money _received = _due;
  final _cashField = TextEditingController();
  final _refField = TextEditingController();
  Uint8List? _photo;
  bool _takingPhoto = false;
  String? _photoError;

  @override
  void dispose() {
    _cashField.dispose();
    _refField.dispose();
    super.dispose();
  }

  bool get _isCash => _method.kind == PaymentKind.cash;

  /// What is left to pay after vouchers, credit and deposits.
  Money get _due => widget.due - Money.sum(_held.map((h) => h.amount));
  Money get _change => _received - _due;

  static ({HeldAccount account, Money amount}) _share(
    HeldAccount account,
    Money due,
  ) =>
      (account: account, amount: account.balance < due ? account.balance : due);

  void _use(HeldAccount account) {
    if (_due.isZero || _held.any((h) => h.account.id == account.id)) return;
    setState(() {
      _held.add(_share(account, _due));
      _resetReceived();
    });
  }

  void _stopUsing(HeldAccount account) => setState(() {
    _held.removeWhere((h) => h.account.id == account.id);
    _resetReceived();
  });

  void _resetReceived() {
    _cashField.clear();
    _received = _due;
  }

  Future<void> _useVoucher() async {
    final voucher = await askVoucher(context);
    if (voucher != null && mounted) _use(voucher);
  }

  bool get _canFinish => !_isCash || !_change.isNegative;

  Future<void> _takePhoto() async {
    setState(() {
      _takingPhoto = true;
      _photoError = null;
    });
    try {
      final bytes = await ref.read(receiptCameraProvider).take();
      if (!mounted) return;
      setState(() => _photo = bytes ?? _photo);
    } catch (_) {
      if (!mounted) return;
      setState(
        () => _photoError =
            'Could not open the camera. You can '
            'finish the sale without a photo.',
      );
    } finally {
      if (mounted) setState(() => _takingPhoto = false);
    }
  }

  void _finish() {
    final reference = _refField.text.trim();
    Navigator.pop(
      context,
      PaymentResult(
        method: _method,
        received: _isCash ? _received : _due,
        reference: _isCash || reference.isEmpty ? null : reference,
        photo: _isCash ? null : _photo,
        held: List.of(_held),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final covered = _due.isZero;
    // Only for an order paid at the counter.
    final canUseHeld = !widget.forLater && widget.methods.length > 1;
    final credit = widget.customerId == null || !canUseHeld
        ? null
        : ref.watch(creditProvider(widget.customerId!)).value;
    final offerCredit =
        credit != null && !_held.any((h) => h.account.id == credit.id);
    final offerVoucher =
        canUseHeld &&
        (ref.watch(vouchersProvider).value ?? const []).isNotEmpty;

    return Padding(
      padding: EdgeInsets.only(
        left: NahumSpace.lg,
        right: NahumSpace.lg,
        bottom: MediaQuery.viewInsetsOf(context).bottom + NahumSpace.lg,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Amount due', style: text.titleMedium),
            Text(widget.due.format(), style: text.displayMedium!.tabular),
            if (_held.isNotEmpty) ...[
              const SizedBox(height: NahumSpace.sm),
              HeldUsed(used: _held, onRemove: _stopUsing),
              const SizedBox(height: NahumSpace.sm),
              AmountRow('Left to pay', _due.format()),
            ],
            if (!covered && (offerCredit || offerVoucher)) ...[
              const SizedBox(height: NahumSpace.sm),
              Wrap(
                spacing: NahumSpace.sm,
                runSpacing: NahumSpace.sm,
                children: [
                  if (offerCredit)
                    OutlinedButton.icon(
                      onPressed: () => _use(credit),
                      icon: const Icon(Icons.savings_outlined),
                      label: Text(
                        'Use ${credit.balance.format()} store credit',
                      ),
                    ),
                  if (offerVoucher)
                    OutlinedButton.icon(
                      onPressed: _useVoucher,
                      icon: const Icon(Icons.card_giftcard),
                      label: const Text('Gift voucher'),
                    ),
                ],
              ),
            ],
            const SizedBox(height: NahumSpace.lg),
            if (!covered) ...[
              Wrap(
                spacing: NahumSpace.sm,
                runSpacing: NahumSpace.sm,
                children: [
                  for (final m in widget.methods)
                    ChoiceChip(
                      label: Text(m.name),
                      selected: m.id == _method.id,
                      showCheckmark: false,
                      onSelected: (_) => setState(() => _method = m),
                    ),
                ],
              ),
              const SizedBox(height: NahumSpace.lg),
              if (ref.watch(paymentQrsProvider).value?[_method.id]
                  case final qr?) ...[
                OutlinedButton.icon(
                  onPressed: () => showDialog<void>(
                    context: context,
                    builder: (context) => Dialog(
                      child: Padding(
                        padding: const EdgeInsets.all(NahumSpace.lg),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Scan to pay with ${_method.name}  ·  '
                              '${_due.format()}',
                              style: text.titleLarge,
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: NahumSpace.md),
                            ConstrainedBox(
                              constraints: const BoxConstraints(
                                maxWidth: 360,
                                maxHeight: 360,
                              ),
                              child: Image.memory(qr, fit: BoxFit.contain),
                            ),
                            const SizedBox(height: NahumSpace.md),
                            FilledButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('Done'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  icon: const Icon(Icons.qr_code_2),
                  label: Text('Show the ${_method.name} QR code'),
                ),
                const SizedBox(height: NahumSpace.md),
              ],
              if (_isCash)
                ..._cashSection(context)
              else
                ..._onlineSection(context),
              const SizedBox(height: NahumSpace.lg),
            ],
            FilledButton(
              autofocus: true,
              onPressed: covered || _canFinish ? _finish : null,
              child: Text(widget.forLater ? 'Take the money' : 'Complete sale'),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _cashSection(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return [
      Text('Cash received', style: text.titleMedium),
      const SizedBox(height: NahumSpace.sm),
      Wrap(
        spacing: NahumSpace.sm,
        runSpacing: NahumSpace.sm,
        children: [
          for (final (i, amount) in quickCashAmounts(_due).indexed)
            ChoiceChip(
              label: Text(i == 0 ? 'Exact' : amount.format()),
              selected: _received == amount && _cashField.text.isEmpty,
              showCheckmark: false,
              onSelected: (_) => setState(() {
                _cashField.clear();
                _received = amount;
              }),
            ),
        ],
      ),
      const SizedBox(height: NahumSpace.md),
      TextField(
        controller: _cashField,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
        ],
        decoration: const InputDecoration(
          labelText: 'Other amount',
          prefixText: '₱ ',
        ),
        onChanged: (v) => setState(() {
          final pesos = double.tryParse(v);
          _received = pesos == null ? _due : Money((pesos * 100).round());
        }),
      ),
      const SizedBox(height: NahumSpace.lg),
      AmountRow(
        _change.isNegative ? 'Short by' : 'Change',
        (_change.isNegative ? -_change : _change).format(),
        style: text.displaySmall,
        color: _change.isNegative ? scheme.error : scheme.secondary,
      ),
    ];
  }

  List<Widget> _onlineSection(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final usesCamera = ref.watch(receiptCameraProvider).usesCamera;
    return [
      Text(
        'Check the payment on the customer\'s phone. '
        '${!widget.photos ? 'A reference is' : 'A reference and a photo are'} optional.',
        style: text.bodyMedium,
      ),
      const SizedBox(height: NahumSpace.md),
      TextField(
        controller: _refField,
        textInputAction: TextInputAction.done,
        decoration: const InputDecoration(
          labelText: 'Reference number (optional)',
        ),
      ),
      const SizedBox(height: NahumSpace.md),
      // Photos are kept with one order's payment.
      if (!widget.photos)
        const SizedBox.shrink()
      else if (_photo == null)
        OutlinedButton.icon(
          onPressed: _takingPhoto ? null : _takePhoto,
          icon: Icon(
            usesCamera ? Icons.photo_camera_outlined : Icons.image_outlined,
          ),
          label: Text(
            usesCamera ? 'Take receipt photo' : 'Add receipt picture',
          ),
        )
      else
        Row(
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.all(NahumRadius.small),
              child: Image.memory(
                _photo!,
                width: 72,
                height: 72,
                fit: BoxFit.cover,
                cacheWidth: 216,
                semanticLabel: 'Receipt photo',
                errorBuilder: (_, _, _) => const SizedBox.square(
                  dimension: 72,
                  child: Icon(Icons.broken_image_outlined),
                ),
              ),
            ),
            const SizedBox(width: NahumSpace.md),
            Expanded(
              child: Text('Receipt photo added', style: text.titleSmall),
            ),
            TextButton(
              onPressed: _takingPhoto ? null : _takePhoto,
              child: Text(usesCamera ? 'Retake' : 'Change'),
            ),
            IconButton(
              tooltip: 'Remove photo',
              onPressed: () => setState(() => _photo = null),
              icon: const Icon(Icons.close),
            ),
          ],
        ),
      if (_photoError != null) ...[
        const SizedBox(height: NahumSpace.sm),
        Text(
          _photoError!,
          style: text.bodySmall!.copyWith(color: scheme.error),
        ),
      ],
    ];
  }
}
