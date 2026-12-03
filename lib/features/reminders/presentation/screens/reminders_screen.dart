import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sayarti/core/format/app_format.dart';
import 'package:sayarti/core/l10n/l10n.dart';
import 'package:sayarti/core/router/routes.dart';
import 'package:sayarti/core/time/today_provider.dart';
import 'package:sayarti/core/widgets/state_views.dart';
import 'package:sayarti/features/garage/presentation/providers/garage_providers.dart';
import 'package:sayarti/features/maintenance/domain/entities/due_status.dart';
import 'package:sayarti/features/reminders/domain/entities/reminder.dart';
import 'package:sayarti/features/reminders/domain/usecases/build_reminders.dart';
import 'package:sayarti/features/reminders/presentation/providers/reminders_providers.dart';
import 'package:sayarti/features/reminders/presentation/widgets/reminder_card.dart';

/// The owner's Reminders tab: everything due, most urgent first
/// (REM-01, REM-02).
class RemindersScreen extends ConsumerWidget {
  /// Creates the screen.
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.remindersTitle)),
      body: AsyncValueView(
        value: ref.watch(remindersProvider),
        onRetry: () => ref.invalidate(carsProvider),
        data: (reminders) => ListView(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 24),
          children: [
            const _OfflineNote(),
            if (reminders.isEmpty)
              EmptyStateView(
                icon: Icons.check_circle_outline,
                title: l10n.remindersEmpty,
              ),
            for (final level in levelsByUrgency)
              ..._group(context, ref, level, [
                for (final r in reminders)
                  if (r.level == level) r,
              ]),
          ],
        ),
      ),
    );
  }

  List<Widget> _group(
    BuildContext context,
    WidgetRef ref,
    DueLevel level,
    List<Reminder> reminders,
  ) {
    if (reminders.isEmpty) return const [];
    final l10n = context.l10n;
    final title = switch (level) {
      DueLevel.overdue => l10n.remindersOverdue,
      DueLevel.dueSoon => l10n.remindersSoon,
      DueLevel.onTrack => l10n.remindersUpcoming,
    };
    // Items still on track need no action, so their buttons stay hidden.
    final actionable = level != DueLevel.onTrack;
    return [
      SectionHeader(title, trailing: _CountBadge(count: reminders.length)),
      for (final reminder in reminders)
        Padding(
          padding: const EdgeInsetsDirectional.only(bottom: 12),
          child: ReminderCard(
            reminder: reminder,
            onTap: () => context.go(Routes.car(reminder.car.id)),
            onDone: actionable ? () => _done(context, reminder) : null,
            onSnooze: actionable ? () => _snooze(context, ref, reminder) : null,
          ),
        ),
    ];
  }

  void _done(BuildContext context, Reminder reminder) {
    final type = reminder.serviceType;
    if (type == null) {
      // Renewing a document happens at the traffic office; the car screen
      // shows the dates to update afterwards.
      context.go(Routes.car(reminder.car.id));
      return;
    }
    unawaited(context.push(Routes.addService(reminder.car.id, type: type)));
  }

  void _snooze(BuildContext context, WidgetRef ref, Reminder reminder) {
    final snoozes = ref.read(snoozeProvider.notifier)
      ..snooze(reminder.id, ref.read(todayProvider));
    showMessage(
      context,
      context.l10n.remindersSnoozed,
      action: SnackBarAction(
        label: context.l10n.actionUndo,
        onPressed: () => snoozes.cancel(reminder.id),
      ),
    );
  }
}

/// Explains that reminders do not depend on the network (REM-01).
class _OfflineNote extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsetsDirectional.only(top: 4, bottom: 4),
      padding: const EdgeInsetsDirectional.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(Icons.schedule, color: theme.colorScheme.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              context.l10n.remindersNote,
              style: theme.textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }
}

/// The number of items in a group.
class _CountBadge extends StatelessWidget {
  const new({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        context.fmt.number(count),
        style: theme.textTheme.labelMedium,
      ),
    );
  }
}
