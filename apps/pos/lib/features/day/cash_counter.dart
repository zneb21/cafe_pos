import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:nahum_domain/nahum_domain.dart';
import 'package:nahum_ui/nahum_ui.dart';

/// Asks how many there are of each bill and coin. Returns them, or null if
/// cancelled. [start] fills in an earlier count.
Future<Map<Money, int>?> countPieces(
  BuildContext context, {
  Map<Money, int> start = const {},
}) => showModalBottomSheet<Map<Money, int>>(
  context: context,
  useRootNavigator: true,
  isScrollControlled: true,
  useSafeArea: true,
  constraints: const BoxConstraints(maxWidth: 520),
  builder: (_) => _Counter(start: start),
);

/// "₱1,000", "₱20", "25¢"
String pieceName(Money m) =>
    m.centavos < 100 ? '${m.centavos}¢' : '₱${m.formatShort()}';

/// "3 × ₱1,000, 1 × ₱500"
String piecesWords(Map<Money, int> pieces) => [
  for (final p in pesoPieces)
    if ((pieces[p] ?? 0) > 0) '${pieces[p]} × ${pieceName(p)}',
].join(', ');

class _Counter extends StatefulWidget {
  const _Counter({required this.start});

  final Map<Money, int> start;

  @override
  State<_Counter> createState() => _CounterState();
}

class _CounterState extends State<_Counter> {
  late final _fields = {
    for (final p in pesoPieces)
      p: TextEditingController(
        text: (widget.start[p] ?? 0) == 0 ? '' : '${widget.start[p]}',
      ),
  };

  @override
  void dispose() {
    for (final f in _fields.values) {
      f.dispose();
    }
    super.dispose();
  }

  static int? _count(String text) {
    final n = int.tryParse(text) ?? 0;
    return n > 0 ? n : null;
  }

  Map<Money, int> get _pieces => {
    for (final MapEntry(:key, :value) in _fields.entries)
      key: ?_count(value.text),
  };

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final pieces = _pieces;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        NahumSpace.lg,
        0,
        NahumSpace.lg,
        MediaQuery.viewInsetsOf(context).bottom + NahumSpace.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('How many of each?', style: text.headlineSmall),
          const SizedBox(height: NahumSpace.sm),
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  for (final (i, p) in pesoPieces.indexed)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Row(
                        children: [
                          Expanded(
                            child: ExcludeSemantics(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  pieceName(p),
                                  style: text.titleMedium!.tabular,
                                ),
                              ),
                            ),
                          ),
                          SizedBox(
                            width: 96,
                            child: Semantics(
                              label: 'How many ${pieceName(p)}',
                              child: TextField(
                                controller: _fields[p],
                                autofocus: i == 0,
                                textAlign: TextAlign.center,
                                keyboardType: TextInputType.number,
                                textInputAction: i == pesoPieces.length - 1
                                    ? TextInputAction.done
                                    : TextInputAction.next,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                  LengthLimitingTextInputFormatter(4),
                                ],
                                decoration: InputDecoration(
                                  hintText: '0',
                                  isDense: true,
                                ),
                                onChanged: (_) => setState(() {}),
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: Text(
                              pieces[p] == null
                                  ? ''
                                  : (p * pieces[p]!).format(),
                              textAlign: TextAlign.right,
                              style: text.bodyLarge!.tabular,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: NahumSpace.md),
          AmountRow('Total', piecesTotal(pieces).format()),
          const SizedBox(height: NahumSpace.md),
          FilledButton(
            onPressed: pieces.isEmpty
                ? null
                : () => Navigator.pop(context, pieces),
            child: const Text('Use this count'),
          ),
        ],
      ),
    );
  }
}
