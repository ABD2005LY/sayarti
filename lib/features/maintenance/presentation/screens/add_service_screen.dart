import 'dart:async';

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
import 'package:sayarti/features/auth/presentation/providers/session_controller.dart';
import 'package:sayarti/features/garage/domain/entities/car.dart';
import 'package:sayarti/features/garage/presentation/providers/garage_providers.dart';
import 'package:sayarti/features/maintenance/domain/entities/oil_type.dart';
import 'package:sayarti/features/maintenance/domain/entities/service_draft.dart';
import 'package:sayarti/features/maintenance/domain/entities/service_interval.dart';
import 'package:sayarti/features/maintenance/domain/entities/service_record.dart';
import 'package:sayarti/features/maintenance/domain/entities/service_type.dart';
import 'package:sayarti/features/maintenance/domain/usecases/calculate_next_service.dart';
import 'package:sayarti/features/maintenance/domain/usecases/estimate_odometer.dart';
import 'package:sayarti/features/maintenance/domain/usecases/validate_service.dart';
import 'package:sayarti/features/maintenance/presentation/providers/maintenance_providers.dart';
import 'package:sayarti/features/maintenance/presentation/widgets/date_field.dart';
import 'package:sayarti/features/maintenance/presentation/widgets/service_type_ui.dart';

/// The add-service form, used by owners (MAINT-01) and by workshops after
/// scanning the owner's code (WS-02).
class AddServiceScreen extends ConsumerStatefulWidget {
  /// Creates the screen for [carId].
  const new({required this.carId, this.initialType, this.token, super.key});

  /// The car the service is added to.
  final String carId;

  /// The type to preselect, such as when a reminder is marked done.
  final ServiceType? initialType;

  /// The redeemed QR token when a workshop adds the service (WS-02).
  final String? token;

  @override
  ConsumerState<AddServiceScreen> createState() => _AddServiceScreenState();
}

class _AddServiceScreenState extends ConsumerState<AddServiceScreen> {
  late ServiceType _type = widget.initialType ?? ServiceType.oil;
  final _km = TextEditingController();
  final _cost = TextEditingController();
  final _notes = TextEditingController();
  late DateTime _date;
  // The typical price follows the chosen type until the user types their
  // own, which is then never overwritten.
  bool _costEdited = false;
  bool _kmFilled = false;
  Map<ServiceField, FieldError> _errors = const {};

  @override
  void initState() {
    super.initState();
    _date = ref.read(todayProvider);
    _cost.text = _plain(_type.typicalCost);
    _fillKm(ref.read(carProvider(widget.carId)).value);
    // When the screen is opened directly the car may still be loading.
    ref.listenManual(
      carProvider(widget.carId),
      (_, next) => setState(() => _fillKm(next.value)),
    );
  }

  @override
  void dispose() {
    _km.dispose();
    _cost.dispose();
    _notes.dispose();
    super.dispose();
  }

  /// Prefills the odometer with today's estimate, once.
  void _fillKm(Car? car) {
    if (_kmFilled || car == null) return;
    _kmFilled = true;
    _km.text =
        '${const EstimateOdometer()(car.usage, ref.read(todayProvider))}';
  }

  static String _plain(double? amount) {
    if (amount == null) return '';
    return amount == amount.roundToDouble() ? '${amount.toInt()}' : '$amount';
  }

  void _selectType(ServiceType type) => setState(() {
    _type = type;
    if (!_costEdited) _cost.text = _plain(type.typicalCost);
  });

  String? _error(ServiceField field) =>
      _errors[field]?.message(context.l10n, context.fmt);

  Future<void> _save(Car car) async {
    final l10n = context.l10n;
    final fmt = context.fmt;
    final costText = _cost.text.trim();
    final draft = ServiceDraft(
      type: _type,
      km: int.tryParse(_km.text.trim()),
      date: _date,
      cost: costText.isEmpty ? null : double.tryParse(costText),
      notes: _notes.text,
    );
    final errors = const ValidateService()(
      draft,
      lastKm: car.lastKm,
      lastKmDate: car.lastKmDate,
      today: ref.read(todayProvider),
    );
    setState(() => _errors = errors);
    if (errors.isNotEmpty) return;

    // Captured before saving: the snack bar actions run after this screen
    // has closed, when its context and ref are gone.
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    final container = ProviderScope.containerOf(context, listen: false);
    // The first name keeps the snack bar's action short enough to fit
    // beside its message on a phone.
    final ownerName = ref.read(userByIdProvider(car.ownerId))?.firstName ?? '';
    final token = widget.token;

    final result = await ref
        .read(addServiceControllerProvider.notifier)
        .submit(widget.carId, draft, token: token);
    if (!mounted) return;
    switch (result) {
      case Err(:final failure):
        showMessage(context, failure.message(l10n, fmt));
      case Ok(:final value) when token == null:
        if (router.canPop()) {
          router.pop();
        } else {
          router.go(Routes.car(car.id));
        }
        messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(l10n.serviceSaved),
              action: SnackBarAction(
                label: l10n.actionUndo,
                onPressed: () => unawaited(
                  container
                      .read(addServiceControllerProvider.notifier)
                      .undo(value.id),
                ),
              ),
            ),
          );
      case Ok():
        router.go(Routes.workshop);
        messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              duration: const Duration(seconds: 6),
              content: Text(l10n.workshopSaved(ownerName)),
              action: SnackBarAction(
                label: l10n.workshopSeeOwner(ownerName),
                onPressed: () => unawaited(_seeAsOwner(container, router, car)),
              ),
            ),
          );
    }
  }

  /// Demo only: switches to the owner's account to show the new record on
  /// the owner's side, as the owner's phone would after the notification.
  static Future<void> _seeAsOwner(
    ProviderContainer container,
    GoRouter router,
    Car car,
  ) async {
    final failure = await container
        .read(sessionProvider.notifier)
        .signInAsDemo(car.ownerId);
    if (failure == null) router.go(Routes.car(car.id));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final car = ref.watch(carProvider(widget.carId));
    return Scaffold(
      appBar: AppBar(title: Text(l10n.addServiceTitle)),
      body: AsyncValueView(
        value: car,
        data: (value) => value == null
            ? EmptyStateView(icon: Icons.search_off, title: l10n.carNotFound)
            : _form(value),
      ),
    );
  }

  Widget _form(Car car) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final today = ref.watch(todayProvider);
    final saving = ref.watch(addServiceControllerProvider).isLoading;
    final ownerName = ref.watch(userByIdProvider(car.ownerId))?.firstName ?? '';
    const gap = SizedBox(height: 16);

    return ListView(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 32),
      children: [
        Text(
          widget.token == null
              ? l10n.addServiceForCar(car.name)
              : l10n.addServiceWorkshopFor(ownerName, car.name),
          style: theme.textTheme.bodyLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        gap,
        Text(l10n.serviceType, style: theme.textTheme.titleSmall),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final type in ServiceType.values)
              ChoiceChip(
                showCheckmark: false,
                avatar: Icon(type.icon, size: 18),
                label: Text(type.label(l10n)),
                selected: type == _type,
                onSelected: (_) => _selectType(type),
              ),
          ],
        ),
        gap,
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: TextField(
                controller: _km,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: l10n.serviceKm,
                  errorText: _error(ServiceField.km),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: DateField(
                label: l10n.serviceDate,
                value: _date,
                firstDate: DateTime(today.year - 10),
                lastDate: today,
                errorText: _error(ServiceField.date),
                onPicked: (day) => setState(() => _date = day),
              ),
            ),
          ],
        ),
        gap,
        TextField(
          controller: _cost,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp('[0-9.]')),
          ],
          onChanged: (_) => _costEdited = true,
          decoration: InputDecoration(
            labelText: l10n.serviceCost,
            errorText: _error(ServiceField.cost),
          ),
        ),
        gap,
        TextField(
          controller: _notes,
          minLines: 1,
          maxLines: 3,
          decoration: InputDecoration(
            labelText: l10n.serviceNotes,
            hintText: l10n.serviceNotesHint,
          ),
        ),
        gap,
        _NextDueCard(
          type: _type,
          km: int.tryParse(_km.text.trim()),
          date: _date,
          oilType: car.oilType,
        ),
        const SizedBox(height: 24),
        FilledButton(
          onPressed: saving ? null : () => _save(car),
          child: saving
              ? const SizedBox.square(
                  dimension: 22,
                  child: CircularProgressIndicator(strokeWidth: 2.5),
                )
              : Text(l10n.actionSave),
        ),
      ],
    );
  }
}

/// Previews when the next service of the chosen type will be due, so the
/// owner sees the rule before saving (MAINT-03).
class _NextDueCard extends StatelessWidget {
  const new({
    required this.type,
    required this.km,
    required this.date,
    required this.oilType,
  });

  final ServiceType type;
  final int? km;
  final DateTime date;
  final OilType oilType;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fmt = context.fmt;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final interval = ServiceInterval.forType(type, oilType);
    final reading = km;

    String body;
    String? rule;
    if (interval == null) {
      body = l10n.ruleNone;
    } else {
      final next = const CalculateNextService()(
        ServiceRecord(type: type, km: reading ?? 0, date: date),
        oilType,
      );
      final dueKm = next?.dueKm;
      final dueDate = fmt.date(next?.dueDate ?? date);
      body = dueKm != null && reading != null && reading > 0
          ? l10n.nextDueBoth(fmt.km(dueKm), dueDate)
          : l10n.nextDueDate(dueDate);
      final months = '${interval.months}';
      final intervalKm = interval.km;
      rule = intervalKm == null
          ? l10n.ruleTime(months)
          : type == ServiceType.oil || type == ServiceType.oilFilter
          ? l10n.ruleOil(fmt.km(intervalKm), months, oilType.label(l10n))
          : l10n.ruleGeneric(fmt.km(intervalKm), months);
    }

    return Container(
      padding: const EdgeInsetsDirectional.all(16),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.event_available, color: scheme.onPrimaryContainer),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.nextDueTitle,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: scheme.onPrimaryContainer,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  body,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onPrimaryContainer,
                  ),
                ),
                if (rule != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    rule,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onPrimaryContainer,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
