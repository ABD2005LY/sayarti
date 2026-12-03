import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:sayarti/core/format/app_format.dart';
import 'package:sayarti/core/l10n/l10n.dart';
import 'package:sayarti/features/reports/domain/entities/spending_summary.dart';

/// A bar chart of spending per month, drawn with plain widgets.
///
/// Six or twelve bars do not justify a chart package; the peak month is
/// painted in the accent colour so the eye finds it first (REP-01).
class MonthlyBars extends StatelessWidget {
  /// Creates the chart for [months], highlighting [peak].
  const new({required this.months, this.peak, super.key});

  /// One entry per month, oldest first.
  final List<MonthTotal> months;

  /// The month with the highest spending, if any.
  final MonthTotal? peak;

  /// Height of the tallest bar.
  static const double barAreaHeight = 140;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final fmt = context.fmt;
    final l10n = context.l10n;
    final highest = months.fold<double>(0, (top, m) => math.max(top, m.total));

    return SizedBox(
      height: barAreaHeight + 28,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (final month in months)
            Expanded(
              child: Semantics(
                label:
                    '${fmt.monthYear(month.month)}: '
                    '${l10n.moneyValue(fmt.money(month.total))}',
                excludeSemantics: true,
                child: Padding(
                  padding: const EdgeInsetsDirectional.symmetric(horizontal: 3),
                  child: Column(
                    children: [
                      Expanded(
                        child: Align(
                          alignment: AlignmentDirectional.bottomCenter,
                          child: FractionallySizedBox(
                            widthFactor: 1,
                            // A sliver stays visible for empty months, so the
                            // axis still reads as a timeline.
                            heightFactor: highest == 0 || month.total == 0
                                ? 0.02
                                : math.max(0.04, month.total / highest),
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: month.total == 0
                                    ? scheme.surfaceContainerHighest
                                    : identical(month, peak)
                                    ? scheme.tertiary
                                    : scheme.primary,
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(6),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      SizedBox(
                        height: 18,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            fmt.monthShort(month.month),
                            style: Theme.of(context).textTheme.labelSmall,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
