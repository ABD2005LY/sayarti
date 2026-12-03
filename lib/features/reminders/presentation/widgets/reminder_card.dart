import 'package:material_ui/material_ui.dart';
import 'package:sayarti/core/format/app_format.dart';
import 'package:sayarti/core/l10n/l10n.dart';
import 'package:sayarti/core/theme/status_colors.dart';
import 'package:sayarti/features/maintenance/presentation/widgets/service_type_ui.dart';
import 'package:sayarti/features/maintenance/presentation/widgets/status_pill.dart';
import 'package:sayarti/features/reminders/domain/entities/reminder.dart';

/// One reminder: what is due, on which car, how soon, and what to do.
class ReminderCard extends StatelessWidget {
  /// Creates the card; [onDone] and [onSnooze] are null for items that need
  /// no action yet, which hides the buttons.
  const new({
    required this.reminder,
    required this.onTap,
    this.onDone,
    this.onSnooze,
    super.key,
  });

  /// The reminder shown.
  final Reminder reminder;

  /// Opens the car.
  final VoidCallback onTap;

  /// Logs the service or opens the car to renew a document.
  final VoidCallback? onDone;

  /// Hides the reminder for a week.
  final VoidCallback? onSnooze;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = context.statusColors;
    final level = reminder.level;
    final type = reminder.serviceType;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsetsDirectional.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: level.background(colors),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(_icon, color: level.foreground(colors)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _title(l10n),
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${reminder.car.name} · ${_detail(context)}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  StatusPill(level),
                ],
              ),
              if (type != null) ...[
                const SizedBox(height: 12),
                DueProgressBar(progress: reminder.progress, level: level),
              ],
              if (onDone != null || onSnooze != null) ...[
                const SizedBox(height: 4),
                Wrap(
                  alignment: WrapAlignment.end,
                  spacing: 8,
                  children: [
                    if (onSnooze != null)
                      TextButton.icon(
                        onPressed: onSnooze,
                        icon: const Icon(Icons.snooze),
                        label: Text(l10n.remindersSnooze),
                      ),
                    if (onDone != null)
                      TextButton.icon(
                        onPressed: onDone,
                        icon: const Icon(Icons.check),
                        label: Text(l10n.remindersDone),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  IconData get _icon => switch (reminder.kind) {
    ReminderKind.service => reminder.serviceType?.icon ?? Icons.build_outlined,
    ReminderKind.insurance => Icons.shield_outlined,
    ReminderKind.registration => Icons.description_outlined,
  };

  String _title(AppLocalizations l10n) => switch (reminder.kind) {
    ReminderKind.service =>
      reminder.serviceType?.label(l10n) ?? l10n.serviceOther,
    ReminderKind.insurance => l10n.reminderInsurance,
    ReminderKind.registration => l10n.reminderRegistration,
  };

  String _detail(BuildContext context) {
    if (reminder.kind == ReminderKind.service) {
      return dueText(
        context,
        level: reminder.level,
        daysLeft: reminder.daysLeft,
        kmLeft: reminder.kmLeft,
      );
    }
    final l10n = context.l10n;
    final fmt = context.fmt;
    final days = reminder.daysLeft;
    return days < 0
        ? l10n.carExpiredAgo(fmt.number(-days))
        : l10n.carExpiresIn(fmt.number(days));
  }
}
