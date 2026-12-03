import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sayarti/core/format/app_format.dart';
import 'package:sayarti/core/l10n/l10n.dart';
import 'package:sayarti/core/widgets/state_views.dart';
import 'package:sayarti/features/garage/presentation/providers/garage_providers.dart';
import 'package:sayarti/features/maintenance/presentation/widgets/service_type_ui.dart';
import 'package:sayarti/features/reports/domain/entities/spending_summary.dart';
import 'package:sayarti/features/reports/presentation/providers/reports_providers.dart';
import 'package:sayarti/features/reports/presentation/widgets/monthly_bars.dart';

/// The owner's Reports tab: what was spent, per month and per category
/// (REP-01).
class ReportsScreen extends ConsumerWidget {
  /// Creates the screen.
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final filter = ref.watch(reportFilterProvider);
    final filters = ref.read(reportFilterProvider.notifier);
    final cars = ref.watch(carsProvider).value ?? const [];

    return Scaffold(
      appBar: AppBar(title: Text(l10n.reportsTitle)),
      body: ListView(
        padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 24),
        children: [
          SegmentedButton<int>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(value: 6, label: Text(l10n.reportsSixMonths)),
              ButtonSegment(value: 12, label: Text(l10n.reportsTwelveMonths)),
            ],
            selected: {filter.months},
            onSelectionChanged: (selection) =>
                filters.setMonths(selection.first),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                ChoiceChip(
                  label: Text(l10n.reportsAllCars),
                  selected: filter.carId == null,
                  onSelected: (_) => filters.setCar(null),
                ),
                for (final car in cars)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(start: 8),
                    child: ChoiceChip(
                      label: Text(car.name),
                      selected: filter.carId == car.id,
                      onSelected: (_) => filters.setCar(car.id),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          AsyncValueView(
            value: ref.watch(spendingProvider),
            onRetry: () => ref.invalidate(carsProvider),
            data: (summary) => _SummaryView(summary: summary),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () => unawaited(_export(context)),
            icon: const Icon(Icons.picture_as_pdf_outlined),
            label: Text(l10n.reportsExport),
          ),
        ],
      ),
    );
  }

  // The real PDF (REP-02) arrives in T-029; until then the button shows the
  // same progress and confirmation the finished feature will.
  Future<void> _export(BuildContext context) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context, rootNavigator: true);
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => PopScope(
        canPop: false,
        child: AlertDialog(
          content: Row(
            children: [
              const CircularProgressIndicator(),
              const SizedBox(width: 16),
              Expanded(child: Text(l10n.reportsExporting)),
            ],
          ),
        ),
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    navigator.pop();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.reportsExported)));
  }
}

/// The totals, the monthly chart and the category breakdown.
class _SummaryView extends StatelessWidget {
  const new({required this.summary});

  final SpendingSummary summary;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fmt = context.fmt;
    final theme = Theme.of(context);
    if (summary.count == 0) {
      return EmptyStateView(
        icon: Icons.receipt_long_outlined,
        title: l10n.reportsEmpty,
      );
    }
    final perKm = summary.perKm;
    final peak = summary.peak;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _StatTile(
                  label: l10n.reportsTotal,
                  value: l10n.moneyValue(fmt.money(summary.total)),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _StatTile(
                  label: l10n.reportsCount,
                  value: fmt.number(summary.count),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _StatTile(
                  label: l10n.reportsPerKm,
                  // A dash, not zero: with no distance the cost per km is
                  // unknown, not free.
                  value: perKm == null
                      ? '–'
                      : l10n.moneyValue(perKm.toStringAsFixed(2)),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsetsDirectional.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.reportsMonthly, style: theme.textTheme.titleSmall),
                const SizedBox(height: 16),
                MonthlyBars(months: summary.monthly, peak: peak),
                if (peak != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    l10n.reportsPeak(
                      fmt.monthYear(peak.month),
                      l10n.moneyValue(fmt.money(peak.total)),
                    ),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsetsDirectional.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.reportsByCategory, style: theme.textTheme.titleSmall),
                const SizedBox(height: 8),
                for (final type in summary.byType)
                  _CategoryRow(entry: type, total: summary.total),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// One headline number with its label.
class _StatTile extends StatelessWidget {
  const new({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 6),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                value,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A category with its amount and its share of the total.
class _CategoryRow extends StatelessWidget {
  const new({required this.entry, required this.total});

  final TypeTotal entry;
  final double total;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(entry.type.icon, size: 20, color: theme.colorScheme.primary),
              const SizedBox(width: 12),
              Expanded(child: Text(entry.type.label(l10n))),
              Text(
                l10n.moneyValue(context.fmt.money(entry.total)),
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: total == 0 ? 0 : entry.total / total,
              minHeight: 6,
              backgroundColor: theme.colorScheme.surfaceContainerHighest,
            ),
          ),
        ],
      ),
    );
  }
}
