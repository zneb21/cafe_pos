import 'package:flutter/material.dart';
import 'package:nahum_domain/nahum_domain.dart';
import 'package:nahum_ui/nahum_ui.dart';

import 'reports_screen.dart';

/// Average sales for each hour of each weekday: darker sells more, and
/// every square also carries its number.
class HeatMap extends StatelessWidget {
  const HeatMap({super.key, required this.report});

  final SalesReport report;

  /// "850", "1.2k", "12k"
  static String _short(Money m) {
    final pesos = (m.centavos / 100).round();
    if (pesos < 1000) return '$pesos';
    final k = pesos / 1000;
    return k >= 9.95 ? '${k.round()}k' : '${k.toStringAsFixed(1)}k';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final small = theme.textTheme.bodySmall!;
    final open = report.weekdaysOpen;
    final hours = hoursInOrder({
      for (final k in report.byWeekHour.keys) k.hour,
    });
    Money each(int day, int hour) {
      final sum = report.byWeekHour[(weekday: day, hour: hour)];
      return sum == null ? Money.zero : sum.scale(1, open[day]!);
    }

    var top = Money.zero;
    ({int day, int hour})? best;
    for (final d in open.keys) {
      for (final h in hours) {
        if (each(d, h) > top) {
          top = each(d, h);
          best = (day: d, hour: h);
        }
      }
    }
    if (best == null) return const SizedBox.shrink();

    Widget square(int d, int h) {
      final amount = open.containsKey(d) ? each(d, h) : Money.zero;
      final share = amount.centavos / top.centavos;
      final fill = amount.isZero
          ? scheme.surface
          : Color.lerp(
              scheme.surface,
              scheme.primary,
              _steps[((share * 8).ceil() - 1).clamp(0, 7)],
            )!;
      final words =
          '${weekdayNames[d - 1]}, ${hourSpan(h)}: '
          '${amount.isZero ? 'no sales' : '${amount.format()} on average'}';
      return Expanded(
        child: Tooltip(
          message: words,
          child: Semantics(
            label: words,
            excludeSemantics: true,
            child: Container(
              constraints: const BoxConstraints(minHeight: 32),
              margin: const EdgeInsets.all(1),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: fill,
                borderRadius: BorderRadius.circular(4),
              ),
              child: amount.isZero
                  ? null
                  : FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        _short(amount),
                        textScaler: _square,
                        style: small.tabular.copyWith(
                          fontWeight: FontWeight.w600,
                          color: _readable(
                            fill,
                            scheme.onSurface,
                            scheme.onPrimary,
                          ),
                        ),
                      ),
                    ),
            ),
          ),
        ),
      );
    }

    final side = MediaQuery.textScalerOf(context).scale(48);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Fullest on ${weekdayNames[best.day - 1]}, ${hourSpan(best.hour)}: '
          'about ${top.format()}.',
          style: theme.textTheme.bodyLarge,
        ),
        const SizedBox(height: NahumSpace.sm),
        ExcludeSemantics(
          child: Row(
            children: [
              SizedBox(width: side),
              for (final name in weekdayNames)
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      name.substring(0, 3),
                      style: small,
                      textScaler: _square,
                    ),
                  ),
                ),
            ],
          ),
        ),
        for (final h in hours)
          Row(
            children: [
              ExcludeSemantics(
                child: SizedBox(
                  width: side,
                  child: Text(hourName(h), style: small),
                ),
              ),
              for (var d = 1; d <= 7; d++) square(d, h),
            ],
          ),
        const SizedBox(height: NahumSpace.xs),
        Text(
          'Average pesos for each hour, on days that were open.',
          style: small,
        ),
      ],
    );
  }

  /// Seven squares share the width, so their words stay one size.
  static const _square = TextScaler.noScaling;

  /// Eight steps from the card to the brand colour, leaving out the middle
  /// tones that neither ink can be read on.
  static const _steps = [0.12, 0.2, 0.28, 0.35, 0.42, 0.7, 0.85, 1.0];

  /// Whichever ink stands out more on [fill].
  static Color _readable(Color fill, Color a, Color b) {
    double contrast(Color c) {
      final x = c.computeLuminance() + 0.05;
      final y = fill.computeLuminance() + 0.05;
      return x > y ? x / y : y / x;
    }

    return contrast(a) >= contrast(b) ? a : b;
  }
}
