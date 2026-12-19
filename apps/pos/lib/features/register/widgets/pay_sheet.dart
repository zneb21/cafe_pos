import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_domain/nahum_domain.dart';
import 'package:nahum_ui/nahum_ui.dart';

import '../../../data/providers.dart';
import '../../settings/settings_providers.dart';
import '../payment.dart';

/// Opens the payment sheet for [due]. Returns null if cancelled.
Future<PaymentResult?> showPaySheet(
  BuildContext context, {
  required Money due,
  List<PaymentMethod> methods = PaymentMethod.defaults,
}) {
  return showModalBottomSheet<PaymentResult>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    constraints: const BoxConstraints(maxWidth: 560),
    builder: (_) => _PaySheet(due: due, methods: methods),
  );
}

class _PaySheet extends ConsumerStatefulWidget {
  const _PaySheet({required this.due, required this.methods});

  final Money due;
  final List<PaymentMethod> methods;

  @override
  ConsumerState<_PaySheet> createState() => _PaySheetState();
}

class _PaySheetState extends ConsumerState<_PaySheet> {
  late PaymentMethod _method = widget.methods.first;
  late Money _received = widget.due;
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
  Money get _change => _received - widget.due;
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
        received: _isCash ? _received : widget.due,
        reference: _isCash || reference.isEmpty ? null : reference,
        photo: _isCash ? null : _photo,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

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
            const SizedBox(height: NahumSpace.lg),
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
                            '${widget.due.format()}',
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
            FilledButton(
              onPressed: _canFinish ? _finish : null,
              child: const Text('Complete sale'),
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
          for (final (i, amount) in quickCashAmounts(widget.due).indexed)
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
          border: OutlineInputBorder(),
        ),
        onChanged: (v) => setState(() {
          final pesos = double.tryParse(v);
          _received = pesos == null ? widget.due : Money((pesos * 100).round());
        }),
      ),
      const SizedBox(height: NahumSpace.lg),
      Row(
        children: [
          Text(
            _change.isNegative ? 'Short by' : 'Change',
            style: text.titleLarge,
          ),
          const Spacer(),
          Text(
            (_change.isNegative ? -_change : _change).format(),
            style: text.displaySmall!.tabular.copyWith(
              color: _change.isNegative ? scheme.error : scheme.secondary,
            ),
          ),
        ],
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
        'A reference and a photo are optional.',
        style: text.bodyMedium,
      ),
      const SizedBox(height: NahumSpace.md),
      TextField(
        controller: _refField,
        textInputAction: TextInputAction.done,
        decoration: const InputDecoration(
          labelText: 'Reference number (optional)',
          border: OutlineInputBorder(),
        ),
      ),
      const SizedBox(height: NahumSpace.md),
      if (_photo == null)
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
