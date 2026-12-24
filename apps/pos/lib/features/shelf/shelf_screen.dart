import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_domain/nahum_domain.dart';
import 'package:nahum_ui/nahum_ui.dart';

import '../../common/format.dart';
import '../../common/forms.dart';
import '../../common/problem.dart';
import '../../common/when_field.dart';
import '../../data/ids.dart';
import '../../data/problem_log.dart';
import '../../data/providers.dart';
import '../customers/customer_picker.dart';
import '../customers/settle.dart';
import '../customers/vouchers_screen.dart';
import '../register/payment.dart';
import '../register/widgets/pay_sheet.dart';
import 'shelf_providers.dart';

/// Bags of beans and books: how many are left, and which books are out.
/// They are sold from the register like anything else.
class ShelfScreen extends ConsumerWidget {
  const ShelfScreen({super.key});

  void _edit(BuildContext context, [ShelfItem? item]) => Navigator.of(
    context,
  ).push(MaterialPageRoute<void>(builder: (_) => ShelfEditor(item: item)));

  Future<void> _takeBack(
    BuildContext context,
    WidgetRef ref,
    BookLoan loan,
  ) async {
    final actions = ref.read(shelfActionsProvider);
    try {
      final deposit = await actions.deposit(loan);
      if (!context.mounted) return;
      if (deposit != null && deposit.balance > Money.zero) {
        final done = await giveBackFlow(
          context,
          ref,
          deposit,
          reason: 'Book returned',
        );
        if (!done) return;
      }
      await actions.takeBack(loan);
    } catch (e, s) {
      ProblemLog.add(e, s);
      if (context.mounted) tryAgain(context, 'This was not saved');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shelf = ref.watch(shelfProvider);
    final out = ref.watch(booksOutProvider).value ?? const [];
    final now = ref.watch(clockProvider)();
    final today = DateTime(now.year, now.month, now.day);
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return FormPage(
      title: 'Beans & books',
      maxWidth: 720,
      bottom: FilledButton.icon(
        onPressed: () => _edit(context),
        icon: const Icon(Icons.add),
        label: const Text('Add to the shelf'),
      ),
      children: [
        if (out.isNotEmpty) ...[
          Text('Lent out', style: text.titleLarge),
          for (final l in out)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text('${l.bookName}, with ${l.borrower}'),
              subtitle: Text(
                l.isLate(today)
                    ? 'Was due ${formatDay(l.dueOn!)}'
                    : l.dueOn == null
                    ? 'Since ${formatDay(l.lentAt)}'
                    : 'Due ${formatDay(l.dueOn!)}',
                style: l.isLate(today) ? TextStyle(color: scheme.error) : null,
              ),
              trailing: OutlinedButton(
                onPressed: () => _takeBack(context, ref, l),
                child: const Text('Returned'),
              ),
            ),
          const SizedBox(height: NahumSpace.lg),
        ],
        ...shelf.when(
          loading: () => const [Center(child: CircularProgressIndicator())],
          error: (e, s) => [
            LoadProblem(
              'Could not load the shelf.',
              error: e,
              stack: s,
              onRetry: () => ref.invalidate(shelfProvider),
            ),
          ],
          data: (items) => [
            if (items.isEmpty)
              const EmptyNote(
                title: 'Nothing on the shelf',
                body:
                    'Add bags of beans with their roast date, or books to '
                    'sell and lend. They show up on the register by '
                    'themselves.',
              ),
            for (final i in items)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(i.name, style: text.titleMedium),
                subtitle: Text(
                  [
                    ?i.detail,
                    if (i.roastedOn != null)
                      switch (i.daysOld(now)!) {
                        0 => 'Roasted today',
                        1 => 'Roasted yesterday',
                        final d => 'Roasted $d days ago',
                      },
                    i.left <= 0 ? 'None left' : '${i.left} left',
                    if (i.lent > 0) '${i.lent} lent out',
                  ].join('  ·  '),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(i.price.format(), style: text.titleSmall!.tabular),
                    if (i.kind == ShelfKind.book && i.left > 0)
                      TextButton(
                        onPressed: () => lendFlow(context, ref, i),
                        child: const Text('Lend'),
                      ),
                  ],
                ),
                onTap: () => _edit(context, i),
              ),
          ],
        ),
      ],
    );
  }
}

/// Who borrows it, until when, and an optional deposit.
Future<void> lendFlow(
  BuildContext context,
  WidgetRef ref,
  ShelfItem book,
) async {
  final who = await askWhoFor(
    context,
    title: 'Who is borrowing it?',
    label: 'Name',
  );
  if (who == null || who.name.trim().isEmpty || !context.mounted) return;
  final terms = await showDialog<({DateTime dueOn, Money? deposit})>(
    context: context,
    builder: (_) => _LendDialog(book: book, now: ref.read(clockProvider)()),
  );
  if (terms == null || !context.mounted) return;
  PaymentResult? paid;
  if (terms.deposit case final amount?) {
    paid = await showPaySheet(context, due: amount, forLater: true);
    if (paid == null || !context.mounted) return;
  }
  try {
    await ref
        .read(shelfActionsProvider)
        .lend(
          book,
          who.name.trim(),
          customerId: who.customer?.id,
          dueOn: terms.dueOn,
          deposit: terms.deposit,
          paid: paid,
        );
  } catch (e, s) {
    ProblemLog.add(e, s);
    if (context.mounted) tryAgain(context, 'This was not saved');
  }
}

class _LendDialog extends StatefulWidget {
  const _LendDialog({required this.book, required this.now});

  final ShelfItem book;
  final DateTime now;

  @override
  State<_LendDialog> createState() => _LendDialogState();
}

class _LendDialogState extends State<_LendDialog> {
  final _deposit = TextEditingController();
  late DateTime _due = _day(14);

  DateTime _day(int from) =>
      DateTime(widget.now.year, widget.now.month, widget.now.day + from);

  @override
  void dispose() {
    _deposit.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final typed = _deposit.text.trim();
    final deposit = parsePesos(typed);
    return AlertDialog(
      title: Text('Lend ${widget.book.name}'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          WhenField(
            label: 'Back by',
            value: _due,
            withTime: false,
            first: _day(0),
            last: _day(365),
            onChanged: (d) => setState(() => _due = d),
          ),
          const SizedBox(height: NahumSpace.md),
          PesoField(
            controller: _deposit,
            label: 'Deposit (optional)',
            helper: 'Given back when the book returns',
            onChanged: () => setState(() {}),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: typed.isNotEmpty && deposit == null
              ? null
              : () => Navigator.pop(context, (
                  dueOn: _due,
                  deposit: deposit == null || deposit.isZero ? null : deposit,
                )),
          child: const Text('Lend it'),
        ),
      ],
    );
  }
}

/// Adds or changes something on the shelf.
class ShelfEditor extends ConsumerStatefulWidget {
  const ShelfEditor({super.key, this.item});

  final ShelfItem? item;

  @override
  ConsumerState<ShelfEditor> createState() => _ShelfEditorState();
}

class _ShelfEditorState extends ConsumerState<ShelfEditor> {
  late final ShelfItem? _old = widget.item;
  late ShelfKind _kind = _old?.kind ?? ShelfKind.beans;
  late final _name = TextEditingController(text: _old?.name);
  late final _detail = TextEditingController(text: _old?.detail);
  late final _price = TextEditingController(text: _pesos(_old?.price));
  late final _cost = TextEditingController(text: _pesos(_old?.cost));
  late final _left = TextEditingController(
    text: _old == null ? '' : '${_old.left < 0 ? 0 : _old.left}',
  );
  late DateTime? _roasted = _old?.roastedOn;
  bool _saving = false;

  static String _pesos(Money? m) =>
      m == null ? '' : (m.centavos / 100).toStringAsFixed(2);

  @override
  void dispose() {
    for (final c in [_name, _detail, _price, _cost, _left]) {
      c.dispose();
    }
    super.dispose();
  }

  bool get _valid =>
      _name.text.trim().isNotEmpty &&
      (parsePesos(_price.text) ?? Money.zero) > Money.zero &&
      (_cost.text.trim().isEmpty || parsePesos(_cost.text) != null) &&
      int.tryParse(_left.text) != null;

  Future<void> _save({bool hidden = false}) async {
    setState(() => _saving = true);
    final detail = _detail.text.trim();
    final old = _old;
    final left = int.parse(_left.text);
    final item = ShelfItem(
      id: old?.id ?? newId(),
      kind: _kind,
      name: _name.text.trim(),
      detail: detail.isEmpty ? null : detail,
      price: parsePesos(_price.text)!,
      cost: parsePesos(_cost.text),
      roastedOn: _kind == ShelfKind.beans ? _roasted : null,
      // Typed as what is on the shelf now; kept as how many there ever were.
      count: left + (old?.sold ?? 0) + (old?.lent ?? 0),
      sold: old?.sold ?? 0,
      lent: old?.lent ?? 0,
      hidden: hidden,
    );
    try {
      await ref.read(shelfActionsProvider).save(item, before: old);
      if (mounted) Navigator.pop(context);
    } catch (e, s) {
      ProblemLog.add(e, s);
      if (!mounted) return;
      setState(() => _saving = false);
      tryAgain(context, 'This was not saved');
    }
  }

  @override
  Widget build(BuildContext context) {
    final now = ref.watch(clockProvider)();
    void changed([Object? _]) => setState(() {});
    const gap = SizedBox(height: NahumSpace.md);
    return FormPage(
      title: _old?.name ?? 'Add to the shelf',
      actions: [BarSave(onPressed: _valid && !_saving ? _save : null)],
      children: [
        Wrap(
          spacing: NahumSpace.sm,
          children: [
            for (final k in ShelfKind.values)
              ChoiceChip(
                label: Text(k.label),
                selected: _kind == k,
                showCheckmark: false,
                onSelected: (_) => setState(() => _kind = k),
              ),
          ],
        ),
        gap,
        TextField(
          controller: _name,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(
            labelText: _kind == ShelfKind.book ? 'Title' : 'Name',
          ),
          onChanged: changed,
        ),
        gap,
        TextField(
          controller: _detail,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(
            labelText: switch (_kind) {
              ShelfKind.book => 'Author (optional)',
              ShelfKind.beans => 'Origin or weight (optional)',
              ShelfKind.other => 'Details (optional)',
            },
          ),
        ),
        gap,
        PesoField(controller: _price, label: 'Price', onChanged: changed),
        gap,
        PesoField(
          controller: _cost,
          label: 'What one cost you (optional)',
          helper: 'For the profit in Reports',
          onChanged: changed,
        ),
        gap,
        TextField(
          controller: _left,
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(4),
          ],
          decoration: const InputDecoration(labelText: 'On the shelf now'),
          onChanged: changed,
        ),
        if (_kind == ShelfKind.beans) ...[
          gap,
          WhenField(
            label: 'Roasted on',
            value: _roasted,
            withTime: false,
            first: DateTime(now.year - 1, now.month, now.day),
            last: now,
            onChanged: (d) => setState(() => _roasted = d),
          ),
        ],
        if (_old != null) ...[
          const SizedBox(height: NahumSpace.lg),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: _valid && !_saving && _old.lent == 0
                  ? () => _save(hidden: true)
                  : null,
              child: const Text('Take it off the shelf'),
            ),
          ),
        ],
      ],
    );
  }
}
