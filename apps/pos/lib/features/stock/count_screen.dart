import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_domain/nahum_domain.dart';
import 'package:nahum_ui/nahum_ui.dart';

import '../../common/forms.dart';
import '../../data/problem_log.dart';
import 'stock_fields.dart';
import 'stock_providers.dart';

/// Walk the shelves and type what is there. Anything left empty is not
/// changed, so counting only the milk is fine.
class CountScreen extends ConsumerStatefulWidget {
  const CountScreen({super.key});

  @override
  ConsumerState<CountScreen> createState() => _CountScreenState();
}

class _CountScreenState extends ConsumerState<CountScreen> {
  final _fields = <String, TextEditingController>{};
  bool _saving = false;

  @override
  void dispose() {
    for (final f in _fields.values) {
      f.dispose();
    }
    super.dispose();
  }

  Future<void> _save(RecipeBook book, Map<String, int> counted) async {
    setState(() => _saving = true);
    try {
      final off = await ref.read(stockActionsProvider).count(counted, book);
      if (!mounted) return;
      final navigator = Navigator.of(context);
      if (off.isNotEmpty) {
        await showDialog<void>(
          context: context,
          builder: (context) => _Result(off: off, book: book),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Everything matches the records.')),
        );
      }
      navigator.pop();
    } catch (e, s) {
      ProblemLog.add(e, s);
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('The count was not saved. Try again.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final book = ref.watch(recipeBookProvider).value ?? const RecipeBook();
    final counted = <String, int>{};
    var bad = false;
    for (final i in book.ingredients.values) {
      final typed = _fields[i.id]?.text.trim() ?? '';
      if (typed.isEmpty) continue;
      final amount = i.unit.parse(typed);
      amount == null ? bad = true : counted[i.id] = amount;
    }
    return FormPage(
      title: 'Count stock',
      bottom: FilledButton(
        onPressed: counted.isEmpty || bad || _saving
            ? null
            : () => _save(book, counted),
        child: Text(
          counted.isEmpty
              ? 'Type what you counted'
              : 'Save ${counted.length} '
                    'count${counted.length == 1 ? '' : 's'}',
        ),
      ),
      children: [
        const Hint(
          'Type what is really there. Leave anything you did not count '
          'empty. For open packs, a good guess is fine.',
        ),
        for (final i in book.ingredients.values)
          Padding(
            padding: const EdgeInsets.only(top: NahumSpace.md),
            child: AmountField(
              controller: _fields.putIfAbsent(i.id, TextEditingController.new),
              unit: i.unit,
              label: i.name,
              helper: 'By the records: ${i.unit.format(i.onHand)}',
              onChanged: () => setState(() {}),
            ),
          ),
      ],
    );
  }
}

class _Result extends StatelessWidget {
  const _Result({required this.off, required this.book});

  final Map<String, int> off;
  final RecipeBook book;

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Count saved'),
    content: SizedBox(
      width: 420,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final MapEntry(key: id, value: by) in off.entries)
              if (book.ingredients[id] case final i?)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(i.name),
                  subtitle: Text(
                    '${i.unit.format(by.abs())} '
                    '${by < 0 ? 'less' : 'more'} than recorded',
                  ),
                  trailing: i.costOf(by.abs()) == null
                      ? null
                      : Text(i.costOf(by.abs())!.format()),
                ),
            const SizedBox(height: NahumSpace.sm),
            const Hint(
              'Small differences are normal. If one keeps coming back, check '
              'its recipe first.',
            ),
          ],
        ),
      ),
    ),
    actions: [
      FilledButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Done'),
      ),
    ],
  );
}
