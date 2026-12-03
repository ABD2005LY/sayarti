import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sayarti/core/format/app_format.dart';
import 'package:sayarti/core/l10n/l10n.dart';
import 'package:sayarti/core/result/result.dart';
import 'package:sayarti/core/time/today_provider.dart';
import 'package:sayarti/core/validation/field_error.dart';
import 'package:sayarti/core/widgets/failure_text.dart';
import 'package:sayarti/core/widgets/state_views.dart';
import 'package:sayarti/features/garage/domain/entities/car_draft.dart';
import 'package:sayarti/features/garage/domain/usecases/validate_car.dart';
import 'package:sayarti/features/garage/presentation/providers/garage_providers.dart';
import 'package:sayarti/features/maintenance/domain/entities/oil_type.dart';
import 'package:sayarti/features/maintenance/presentation/widgets/date_field.dart';
import 'package:sayarti/features/maintenance/presentation/widgets/service_type_ui.dart';

/// The add-car form (CAR-01).
class AddCarScreen extends ConsumerStatefulWidget {
  /// Creates the screen.
  const new({super.key});

  @override
  ConsumerState<AddCarScreen> createState() => _AddCarScreenState();
}

class _AddCarScreenState extends ConsumerState<AddCarScreen> {
  /// The makes most common in Libya; anything else is typed in.
  static const List<String> _makes = [
    'Toyota',
    'Hyundai',
    'Kia',
    'Nissan',
    'Chevrolet',
    'Mercedes-Benz',
    'Volkswagen',
    'Mitsubishi',
  ];

  /// Marks the "Other" entry of the make list.
  static const String _otherMake = '';

  // Example values let a demo add a car in one tap; the owner overwrites
  // them, and the note above the form says so.
  final _model = TextEditingController(text: 'Yaris');
  final _otherMakeName = TextEditingController();
  final _year = TextEditingController(text: '2020');
  final _plate = TextEditingController(text: '5-731842');
  final _odometer = TextEditingController(text: '84500');
  final _avgDailyKm = TextEditingController(text: '40');
  String _make = 'Toyota';
  OilType _oilType = OilType.semiSynthetic;
  late DateTime _insuranceExpiry;
  late DateTime _registrationExpiry;
  Map<CarField, FieldError> _errors = const {};

  @override
  void initState() {
    super.initState();
    final today = ref.read(todayProvider);
    _insuranceExpiry = DateTime(today.year, today.month + 6, today.day);
    _registrationExpiry = DateTime(today.year, today.month + 10, today.day);
  }

  @override
  void dispose() {
    _model.dispose();
    _otherMakeName.dispose();
    _year.dispose();
    _plate.dispose();
    _odometer.dispose();
    _avgDailyKm.dispose();
    super.dispose();
  }

  CarDraft get _draft => CarDraft(
    make: _make == _otherMake ? _otherMakeName.text : _make,
    model: _model.text,
    year: int.tryParse(_year.text.trim()),
    plate: _plate.text,
    odometer: int.tryParse(_odometer.text.trim()),
    avgDailyKm: int.tryParse(_avgDailyKm.text.trim()),
    oilType: _oilType,
    insuranceExpiry: _insuranceExpiry,
    registrationExpiry: _registrationExpiry,
  );

  Future<void> _save() async {
    final l10n = context.l10n;
    final fmt = context.fmt;
    final draft = _draft;
    final errors = const ValidateCar()(draft, ref.read(todayProvider));
    setState(() => _errors = errors);
    if (errors.isNotEmpty) return;

    final result = await ref
        .read(addCarControllerProvider.notifier)
        .submit(draft);
    if (!mounted) return;
    switch (result) {
      case Ok():
        showMessage(context, l10n.carSaved);
        context.pop();
      case Err(:final failure):
        showMessage(context, failure.message(l10n, fmt));
    }
  }

  String? _error(CarField field) =>
      _errors[field]?.message(context.l10n, context.fmt);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final today = ref.watch(todayProvider);
    final saving = ref.watch(addCarControllerProvider).isLoading;
    final digits = [FilteringTextInputFormatter.digitsOnly];
    const gap = SizedBox(height: 16);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.addCarTitle)),
      body: ListView(
        padding: const EdgeInsetsDirectional.all(16),
        children: [
          Row(
            children: [
              Icon(
                Icons.info_outline,
                size: 18,
                color: theme.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.carExample,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          gap,
          DropdownButtonFormField<String>(
            initialValue: _make,
            decoration: InputDecoration(
              labelText: l10n.carMake,
              errorText: _make == _otherMake ? null : _error(CarField.make),
            ),
            items: [
              for (final make in _makes)
                DropdownMenuItem(value: make, child: Text(make)),
              DropdownMenuItem(value: _otherMake, child: Text(l10n.makeOther)),
            ],
            onChanged: (value) => setState(() => _make = value ?? _make),
          ),
          if (_make == _otherMake) ...[
            gap,
            TextField(
              controller: _otherMakeName,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: l10n.carMake,
                errorText: _error(CarField.make),
              ),
            ),
          ],
          gap,
          TextField(
            controller: _model,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              labelText: l10n.carModel,
              errorText: _error(CarField.model),
            ),
          ),
          gap,
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: TextField(
                  controller: _year,
                  keyboardType: TextInputType.number,
                  inputFormatters: digits,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: l10n.carYear,
                    errorText: _error(CarField.year),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _plate,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: l10n.carPlate,
                    errorText: _error(CarField.plate),
                  ),
                ),
              ),
            ],
          ),
          gap,
          TextField(
            controller: _odometer,
            keyboardType: TextInputType.number,
            inputFormatters: digits,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              labelText: l10n.carOdometer,
              errorText: _error(CarField.odometer),
            ),
          ),
          gap,
          TextField(
            controller: _avgDailyKm,
            keyboardType: TextInputType.number,
            inputFormatters: digits,
            decoration: InputDecoration(
              labelText: l10n.carAvgKm,
              helperText: l10n.carAvgHint,
              errorText: _error(CarField.avgDailyKm),
            ),
          ),
          gap,
          Text(l10n.carOilType, style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          SegmentedButton<OilType>(
            segments: [
              for (final oil in OilType.values)
                ButtonSegment(value: oil, label: Text(oil.label(l10n))),
            ],
            selected: {_oilType},
            onSelectionChanged: (selected) =>
                setState(() => _oilType = selected.first),
          ),
          gap,
          DateField(
            label: l10n.carInsuranceExpiry,
            value: _insuranceExpiry,
            firstDate: DateTime(today.year - 1),
            lastDate: DateTime(today.year + 5),
            errorText: _error(CarField.insuranceExpiry),
            onPicked: (day) => setState(() => _insuranceExpiry = day),
          ),
          gap,
          DateField(
            label: l10n.carRegistrationExpiry,
            value: _registrationExpiry,
            firstDate: DateTime(today.year - 1),
            lastDate: DateTime(today.year + 5),
            errorText: _error(CarField.registrationExpiry),
            onPicked: (day) => setState(() => _registrationExpiry = day),
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: saving ? null : _save,
            child: saving
                ? const SizedBox.square(
                    dimension: 22,
                    child: CircularProgressIndicator(strokeWidth: 2.5),
                  )
                : Text(l10n.actionSave),
          ),
        ],
      ),
    );
  }
}
