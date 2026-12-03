import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sayarti/core/format/app_format.dart';
import 'package:sayarti/core/l10n/l10n.dart';
import 'package:sayarti/core/result/result.dart';
import 'package:sayarti/core/router/routes.dart';
import 'package:sayarti/core/time/today_provider.dart';
import 'package:sayarti/core/validation/field_error.dart';
import 'package:sayarti/core/widgets/failure_text.dart';
import 'package:sayarti/core/widgets/state_views.dart';
import 'package:sayarti/features/garage/domain/entities/car.dart';
import 'package:sayarti/features/garage/domain/entities/document_status.dart';
import 'package:sayarti/features/garage/domain/usecases/validate_odometer.dart';
import 'package:sayarti/features/garage/presentation/providers/garage_providers.dart';
import 'package:sayarti/features/garage/presentation/widgets/car_widgets.dart';
import 'package:sayarti/features/maintenance/domain/entities/service_author.dart';
import 'package:sayarti/features/maintenance/domain/entities/service_entry.dart';
import 'package:sayarti/features/maintenance/domain/usecases/estimate_odometer.dart';
import 'package:sayarti/features/maintenance/presentation/providers/maintenance_providers.dart';
import 'package:sayarti/features/maintenance/presentation/widgets/service_type_ui.dart';
import 'package:sayarti/features/maintenance/presentation/widgets/status_pill.dart';
import 'package:sayarti/features/reminders/domain/entities/reminder.dart';
import 'package:sayarti/features/reminders/presentation/providers/reminders_providers.dart';

/// One car: odometer, next services and service history (CAR-02, MAINT-02).
class CarDetailsScreen extends ConsumerStatefulWidget {
  /// Creates the screen for [carId].
  const new({required this.carId, super.key});

  /// The car shown.
  final String carId;

  @override
  ConsumerState<CarDetailsScreen> createState() => _CarDetailsScreenState();
}

class _CarDetailsScreenState extends ConsumerState<CarDetailsScreen> {
  /// Records shown per page of the history (MAINT-02).
  static const int _pageSize = 20;

  int _visible = _pageSize;

  Future<void> _updateOdometer(Car car) async {
    final l10n = context.l10n;
    final fmt = context.fmt;
    final km = await showDialog<int>(
      context: context,
      builder: (_) => _OdometerDialog(lastKm: car.lastKm),
    );
    if (km == null || !mounted) return;
    final result = await ref
        .read(odometerControllerProvider.notifier)
        .update(car.id, km);
    if (!mounted) return;
    showMessage(context, switch (result) {
      Ok() => l10n.carOdometerSaved,
      Err(:final failure) => failure.message(l10n, fmt),
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final car = ref.watch(carProvider(widget.carId));
    return Scaffold(
      appBar: AppBar(title: Text(car.value?.name ?? '')),
      body: AsyncValueView(
        value: car,
        data: (value) => value == null
            ? EmptyStateView(icon: Icons.search_off, title: l10n.carNotFound)
            : _body(value),
      ),
    );
  }

  Widget _body(Car car) {
    final l10n = context.l10n;
    final reminders =
        ref.watch(carRemindersProvider(car.id)).value ?? const <Reminder>[];
    final services = ref.watch(carServicesProvider(car.id));
    final saving = ref.watch(odometerControllerProvider).isLoading;

    return ListView(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 32),
      children: [
        _OdometerCard(
          car: car,
          saving: saving,
          onUpdate: () => _updateOdometer(car),
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: () => context.push(Routes.addService(car.id)),
          icon: const Icon(Icons.build_outlined),
          label: Text(l10n.carAddService),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () => context.push(Routes.showQr(car.id)),
          icon: const Icon(Icons.qr_code_2),
          label: Text(l10n.carShowQr),
        ),
        SectionHeader(l10n.carNextServices),
        if (reminders.isNotEmpty)
          Card(
            child: Column(
              children: [
                for (final (index, reminder) in reminders.indexed) ...[
                  if (index > 0) const Divider(height: 1, indent: 16),
                  _ReminderTile(reminder),
                ],
              ],
            ),
          ),
        SectionHeader(l10n.carHistory),
        AsyncValueView(value: services, data: _history),
      ],
    );
  }

  Widget _history(List<ServiceEntry> list) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    if (list.isEmpty) {
      return Padding(
        padding: const EdgeInsetsDirectional.symmetric(vertical: 16),
        child: Text(
          l10n.carHistoryEmpty,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      );
    }
    final shown = list.take(_visible).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          child: Column(
            children: [
              for (final (index, entry) in shown.indexed) ...[
                if (index > 0) const Divider(height: 1, indent: 16),
                _HistoryTile(entry),
              ],
            ],
          ),
        ),
        if (list.length > _visible)
          Padding(
            padding: const EdgeInsetsDirectional.only(top: 8),
            child: TextButton(
              onPressed: () => setState(() => _visible += _pageSize),
              child: Text(l10n.actionLoadMore),
            ),
          ),
      ],
    );
  }
}

class _OdometerCard extends ConsumerWidget {
  const new({required this.car, required this.saving, required this.onUpdate});

  final Car car;
  final bool saving;
  final VoidCallback onUpdate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final fmt = context.fmt;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final estimated = const EstimateOdometer()(
      car.usage,
      ref.watch(todayProvider),
    );
    return Card(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.speed, size: 20, color: muted),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.garageEstimated,
                    style: theme.textTheme.labelLarge?.copyWith(color: muted),
                  ),
                ),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(64, 48),
                  ),
                  onPressed: saving ? null : onUpdate,
                  child: Text(l10n.carUpdate),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              l10n.kmValue(fmt.km(estimated)),
              style: theme.textTheme.displaySmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.carLastRecord(fmt.km(car.lastKm), fmt.date(car.lastKmDate)),
              style: theme.textTheme.bodyMedium?.copyWith(color: muted),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReminderTile extends StatelessWidget {
  const new(this.reminder);

  final Reminder reminder;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final type = reminder.serviceType;
    final (icon, title) = switch (reminder.kind) {
      ReminderKind.service => (
        type?.icon ?? Icons.build_outlined,
        type?.label(l10n) ?? '',
      ),
      ReminderKind.insurance => (
        documentIcon(CarDocument.insurance),
        l10n.garageInsurance,
      ),
      ReminderKind.registration => (
        documentIcon(CarDocument.registration),
        l10n.garageRegistration,
      ),
    };
    final days = reminder.daysLeft;
    final subtitle = reminder.kind == ReminderKind.service
        ? dueText(
            context,
            level: reminder.level,
            daysLeft: days,
            kmLeft: reminder.kmLeft,
          )
        : days < 0
        ? l10n.carExpiredAgo('${-days}')
        : l10n.carExpiresIn('$days');
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: StatusPill(reminder.level),
    );
  }
}

class _HistoryTile extends StatelessWidget {
  const new(this.entry);

  final ServiceEntry entry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fmt = context.fmt;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final byWorkshop = entry.addedBy.kind == AuthorKind.workshop;
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: 16,
        vertical: 12,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: theme.colorScheme.surfaceContainerHigh,
            child: Icon(entry.type.icon, size: 20, color: muted),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.type.label(l10n),
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${fmt.date(entry.date)} · '
                  '${l10n.kmValue(fmt.km(entry.km))}',
                  style: theme.textTheme.bodyMedium?.copyWith(color: muted),
                ),
                const SizedBox(height: 4),
                // Workshop records stand out: they were written by someone
                // else, through the owner's QR code (MAINT-02).
                Row(
                  children: [
                    Icon(
                      byWorkshop ? Icons.store_outlined : Icons.person_outline,
                      size: 16,
                      color: byWorkshop ? theme.colorScheme.primary : muted,
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        byWorkshop
                            ? l10n.carByWorkshop(entry.addedBy.name)
                            : l10n.carByYou,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: byWorkshop ? theme.colorScheme.primary : muted,
                          fontWeight: byWorkshop ? FontWeight.w700 : null,
                        ),
                      ),
                    ),
                  ],
                ),
                if (entry.notes.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(entry.notes, style: theme.textTheme.bodySmall),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            l10n.moneyValue(fmt.money(entry.cost)),
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

/// Asks for a new odometer reading and returns it once it is valid.
class _OdometerDialog extends StatefulWidget {
  const new({required this.lastKm});

  final int lastKm;

  @override
  State<_OdometerDialog> createState() => _OdometerDialogState();
}

class _OdometerDialogState extends State<_OdometerDialog> {
  late final TextEditingController _km = TextEditingController(
    text: '${widget.lastKm}',
  );
  FieldError? _error;

  @override
  void dispose() {
    _km.dispose();
    super.dispose();
  }

  void _submit() {
    final km = int.tryParse(_km.text.trim());
    final error = const ValidateOdometer()(km, widget.lastKm);
    if (error != null || km == null) {
      setState(() => _error = error);
      return;
    }
    Navigator.of(context).pop(km);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    const compact = Size(64, 48);
    return AlertDialog(
      title: Text(l10n.carUpdateTitle),
      content: TextField(
        controller: _km,
        autofocus: true,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        onSubmitted: (_) => _submit(),
        decoration: InputDecoration(
          labelText: l10n.carNewKm,
          errorText: _error?.message(l10n, context.fmt),
        ),
      ),
      actions: [
        TextButton(
          style: TextButton.styleFrom(minimumSize: compact),
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.actionCancel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: compact),
          onPressed: _submit,
          child: Text(l10n.actionSave),
        ),
      ],
    );
  }
}
