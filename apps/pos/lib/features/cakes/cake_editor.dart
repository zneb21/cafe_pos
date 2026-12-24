import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_domain/nahum_domain.dart';
import 'package:nahum_ui/nahum_ui.dart';

import '../menu_admin/menu_photo.dart';
import '../../common/format.dart';
import '../../common/forms.dart';
import '../../common/when_field.dart';
import '../../data/ids.dart';
import '../../data/problem_log.dart';
import '../../data/providers.dart';
import '../customers/customer_picker.dart';
import '../customers/settle.dart';
import 'cake_providers.dart';

/// Takes or changes a cake order. Pops with the saved cake.
class CakeEditor extends ConsumerStatefulWidget {
  const CakeEditor({super.key, this.cake});

  final CakeOrder? cake;

  @override
  ConsumerState<CakeEditor> createState() => _CakeEditorState();
}

class _CakeEditorState extends ConsumerState<CakeEditor> {
  late final CakeOrder? _old = widget.cake;
  late final _phone = TextEditingController(text: _old?.phone);
  late final _details = TextEditingController(text: _old?.details);
  late final _dedication = TextEditingController(text: _old?.dedication);
  late final _price = TextEditingController(
    text: _old == null ? '' : (_old.price.centavos / 100).toStringAsFixed(2),
  );
  late String _name = _old?.name ?? '';
  late String? _customerId = _old?.customerId;
  late DateTime _pickup = _old?.pickupAt ?? _tomorrow();
  Uint8List? _photo;
  bool _saving = false;

  /// Tomorrow at 3 PM, a likely time that is easy to change.
  DateTime _tomorrow() {
    final now = ref.read(clockProvider)();
    return DateTime(now.year, now.month, now.day + 1, 15);
  }

  @override
  void dispose() {
    for (final c in [_phone, _details, _dedication, _price]) {
      c.dispose();
    }
    super.dispose();
  }

  Money? get _priceValue => parsePesos(_price.text);
  bool get _valid =>
      _name.isNotEmpty &&
      _details.text.trim().isNotEmpty &&
      (_priceValue ?? Money.zero) > Money.zero &&
      // The deposit cannot be more than the cake.
      _priceValue! >= (_old?.deposit ?? Money.zero);

  Future<void> _who() async {
    final who = await askWhoFor(
      context,
      title: 'Who is the cake for?',
      label: 'Name',
      initial: _name,
    );
    if (who == null || !mounted) return;
    setState(() {
      _name = who.name.trim();
      _customerId = who.customer?.id;
      if (_phone.text.isEmpty) _phone.text = who.customer?.phone ?? '';
    });
  }

  Future<void> _takePhoto() async {
    try {
      final bytes = await ref.read(receiptCameraProvider).take();
      if (bytes != null && mounted) setState(() => _photo = bytes);
    } catch (e, s) {
      ProblemLog.add(e, s);
      if (mounted) tryAgain(context, 'The picture could not be added');
    }
  }

  static String? _text(TextEditingController c) =>
      c.text.trim().isEmpty ? null : c.text.trim();

  Future<void> _save() async {
    setState(() => _saving = true);
    final cake = CakeOrder(
      id: _old?.id ?? newId(),
      createdAt: _old?.createdAt ?? ref.read(clockProvider)(),
      name: _name,
      customerId: _customerId,
      phone: _text(_phone),
      pickupAt: _pickup,
      details: _details.text.trim(),
      dedication: _text(_dedication),
      price: _priceValue!,
      photo: _old?.photo,
      isReady: _old?.isReady ?? false,
      heldId: _old?.heldId,
    );
    try {
      await ref
          .read(cakeActionsProvider)
          .save(cake, photo: _photo, isNew: _old == null);
      if (mounted) Navigator.pop(context, cake);
    } catch (e, s) {
      ProblemLog.add(e, s);
      if (!mounted) return;
      setState(() => _saving = false);
      tryAgain(context, 'The cake order was not saved');
    }
  }

  @override
  Widget build(BuildContext context) {
    final now = ref.watch(clockProvider)();
    final today = DateTime(now.year, now.month, now.day);
    final camera = ref.watch(receiptCameraProvider).usesCamera;
    final old = _old?.photo;
    void changed([Object? _]) => setState(() {});
    const gap = SizedBox(height: NahumSpace.md);
    return FormPage(
      title: _old == null ? 'New cake order' : 'Cake for $_name',
      actions: [BarSave(onPressed: _valid && !_saving ? _save : null)],
      children: [
        OutlinedButton.icon(
          onPressed: _who,
          icon: const Icon(Icons.person_outline),
          label: Text(_name.isEmpty ? 'Who is it for?' : _name),
        ),
        gap,
        TextField(
          controller: _phone,
          keyboardType: TextInputType.phone,
          decoration: const InputDecoration(
            labelText: 'Phone (optional)',
            helperText: 'To call them if something changes',
          ),
        ),
        gap,
        WhenField(
          label: 'Pick-up',
          value: _pickup,
          first: _pickup.isBefore(today) ? _pickup : today,
          last: DateTime(now.year + 1, now.month, now.day),
          onChanged: (d) => setState(() => _pickup = d),
        ),
        gap,
        TextField(
          controller: _details,
          textCapitalization: TextCapitalization.sentences,
          minLines: 2,
          maxLines: 5,
          decoration: const InputDecoration(
            labelText: 'The cake',
            helperText: 'Flavour, size, colours',
          ),
          onChanged: changed,
        ),
        gap,
        TextField(
          controller: _dedication,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            labelText: 'Words on the cake (optional)',
          ),
        ),
        gap,
        PesoField(controller: _price, label: 'Price', onChanged: changed),
        gap,
        if (_photo != null)
          _Picture(MemoryImage(_photo!))
        else if (old != null)
          if (ref.watch(pictureProvider(old)).value case final bytes?)
            _Picture(MemoryImage(bytes)),
        OutlinedButton.icon(
          onPressed: _takePhoto,
          icon: Icon(
            camera ? Icons.photo_camera_outlined : Icons.image_outlined,
          ),
          label: Text(
            _photo != null || old != null
                ? 'Change the picture'
                : 'Add a picture of the design',
          ),
        ),
      ],
    );
  }
}

class _Picture extends StatelessWidget {
  const _Picture(this.image);

  final ImageProvider image;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: NahumSpace.sm),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Image(
        image: image,
        height: 200,
        fit: BoxFit.contain,
        semanticLabel: 'The design of the cake',
      ),
    ),
  );
}
