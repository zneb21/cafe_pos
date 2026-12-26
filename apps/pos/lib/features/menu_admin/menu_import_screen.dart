import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nahum_domain/nahum_domain.dart';
import 'package:nahum_ui/nahum_ui.dart';

import '../../common/format.dart';
import '../../common/forms.dart';
import '../../data/file_access.dart';
import '../../data/problem_log.dart';
import '../../data/providers.dart';
import '../customers/settle.dart';
import '../register/menu_provider.dart';

/// Saves the menu as a spreadsheet the owner can change and load again.
Future<void> saveMenuSpreadsheet(BuildContext context, WidgetRef ref) async {
  try {
    final menu = await ref.read(menuProvider.future);
    final saved = await ref
        .read(fileAccessProvider)
        .save(
          'cafe-nahum-menu-${fileDate(ref.read(clockProvider)())}.csv',
          utf8.encode('\uFEFF${menuToCsv(menu)}'),
          mimeType: 'text/csv',
        );
    if (saved && context.mounted) tell(context, 'Menu saved.');
  } catch (e, s) {
    ProblemLog.add(e, s);
    if (context.mounted) tryAgain(context, 'The menu was not saved');
  }
}

/// Picks a menu spreadsheet and shows what it would change.
Future<void> loadMenuSpreadsheet(BuildContext context, WidgetRef ref) async {
  try {
    final file = await ref.read(fileAccessProvider).open(extensions: ['csv']);
    if (file == null || !context.mounted) return;
    final words = _read(file.bytes);
    // Checked before opening the page, so a wrong file is said at once.
    importMenu(await ref.read(menuProvider.future), words);
    if (!context.mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => MenuImportScreen(words: words)),
    );
  } on FormatException catch (e) {
    if (context.mounted) tell(context, e.message);
  } catch (e, s) {
    ProblemLog.add(e, s);
    if (context.mounted) tryAgain(context, 'The file could not be read');
  }
}

/// Excel saves plain CSV files in the older Windows letters.
String _read(Uint8List bytes) {
  try {
    return utf8.decode(bytes);
  } on FormatException {
    return latin1.decode(bytes);
  }
}

/// Everything a spreadsheet would change on the menu, before it does.
class MenuImportScreen extends ConsumerStatefulWidget {
  const MenuImportScreen({super.key, required this.words});

  final String words;

  @override
  ConsumerState<MenuImportScreen> createState() => _MenuImportScreenState();
}

class _MenuImportScreenState extends ConsumerState<MenuImportScreen> {
  bool _saving = false;

  Future<void> _apply() async {
    setState(() => _saving = true);
    try {
      await ref
          .read(menuEditorProvider)
          .update((m) => importMenu(m, widget.words).menu);
      if (!mounted) return;
      tell(context, 'The menu is changed.');
      Navigator.pop(context);
    } catch (e, s) {
      ProblemLog.add(e, s);
      if (!mounted) return;
      setState(() => _saving = false);
      tryAgain(context, 'The menu was not changed');
    }
  }

  @override
  Widget build(BuildContext context) {
    final menu = ref.watch(menuProvider).value;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    if (menu == null) {
      return const NahumPage(body: Center(child: CircularProgressIndicator()));
    }
    final result = importMenu(menu, widget.words);
    final changes = menuChanges(menu, result.menu);
    final n = changes.length;
    return FormPage(
      title: 'Check the changes',
      bottom: n == 0
          ? null
          : FilledButton(
              onPressed: _saving ? null : _apply,
              child: Text(n == 1 ? 'Make this change' : 'Make $n changes'),
            ),
      children: [
        Hint(
          n == 0
              ? 'Everything in the file is already on the menu.'
              : 'Nothing is changed yet. What the file leaves out stays as '
                    'it is.',
        ),
        const SizedBox(height: NahumSpace.md),
        if (result.problems.isNotEmpty) ...[
          Text('Left out', style: text.titleMedium),
          for (final p in result.problems)
            Padding(
              padding: const EdgeInsets.only(top: NahumSpace.xs),
              child: Text(
                p,
                style: text.bodyLarge!.copyWith(color: scheme.error),
              ),
            ),
          const SizedBox(height: NahumSpace.lg),
        ],
        if (n > 0) Text('Changes', style: text.titleMedium),
        for (final c in changes)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: NahumSpace.xs),
            child: Text(c, style: text.bodyLarge),
          ),
      ],
    );
  }
}
