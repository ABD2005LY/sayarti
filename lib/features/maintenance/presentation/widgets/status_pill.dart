import 'package:material_ui/material_ui.dart';
import 'package:sayarti/core/format/app_format.dart';
import 'package:sayarti/core/l10n/l10n.dart';
import 'package:sayarti/core/theme/status_colors.dart';
import 'package:sayarti/features/maintenance/domain/entities/due_status.dart';

/// Colours and labels of the urgency levels.
extension DueLevelUi on DueLevel {
  /// The translated label: "On track", "Due soon" or "Overdue".
  String label(AppLocalizations l10n) => switch (this) {
    DueLevel.onTrack => l10n.levelOnTrack,
    DueLevel.dueSoon => l10n.levelDueSoon,
    DueLevel.overdue => l10n.levelOverdue,
  };

  /// The text colour of the level.
  Color foreground(StatusColors colors) => switch (this) {
    DueLevel.onTrack => colors.good,
    DueLevel.dueSoon => colors.warning,
    DueLevel.overdue => colors.critical,
  };

  /// The background colour of the level.
  Color background(StatusColors colors) => switch (this) {
    DueLevel.onTrack => colors.goodContainer,
    DueLevel.dueSoon => colors.warningContainer,
    DueLevel.overdue => colors.criticalContainer,
  };
}

/// A rounded label showing an urgency level.
class StatusPill extends StatelessWidget {
  /// Creates a pill for [level].
  const new(this.level, {super.key});

  /// The level shown.
  final DueLevel level;

  @override
  Widget build(BuildContext context) {
    final colors = context.statusColors;
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: 12,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: level.background(colors),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        level.label(context.l10n),
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: level.foreground(colors),
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

/// A progress bar coloured by urgency level.
class DueProgressBar extends StatelessWidget {
  /// Creates a bar filled to [progress] (0 to 1).
  const new({required this.progress, required this.level, super.key});

  /// Share of the interval used.
  final double progress;

  /// The level that sets the colour.
  final DueLevel level;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(999),
    child: LinearProgressIndicator(
      value: progress.clamp(0, 1),
      minHeight: 8,
      color: level.foreground(context.statusColors),
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
    ),
  );
}

/// The "400 km or 133 days left" text for a due point.
///
/// [kmLeft] is null for time-only services; negative values mean late.
String dueText(
  BuildContext context, {
  required DueLevel level,
  required int daysLeft,
  int? kmLeft,
}) {
  final l10n = context.l10n;
  final fmt = context.fmt;
  if (level == DueLevel.overdue) {
    return kmLeft != null && kmLeft < 0
        ? l10n.leftKmPast(fmt.km(-kmLeft))
        : l10n.leftDaysPast(fmt.number(-daysLeft));
  }
  return kmLeft != null
      ? l10n.leftBoth(fmt.km(kmLeft), fmt.number(daysLeft))
      : l10n.leftDays(fmt.number(daysLeft));
}
