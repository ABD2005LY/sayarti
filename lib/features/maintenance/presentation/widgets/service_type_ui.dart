import 'package:material_ui/material_ui.dart';
import 'package:sayarti/core/l10n/l10n.dart';
import 'package:sayarti/features/maintenance/domain/entities/oil_type.dart';
import 'package:sayarti/features/maintenance/domain/entities/service_type.dart';

/// Translated names and icons of the service types.
extension ServiceTypeUi on ServiceType {
  /// The translated name, such as "Oil change".
  String label(AppLocalizations l10n) => switch (this) {
    ServiceType.oil => l10n.serviceOil,
    ServiceType.oilFilter => l10n.serviceOilFilter,
    ServiceType.airFilter => l10n.serviceAirFilter,
    ServiceType.tires => l10n.serviceTires,
    ServiceType.brakes => l10n.serviceBrakes,
    ServiceType.battery => l10n.serviceBattery,
    ServiceType.other => l10n.serviceOther,
  };

  /// The icon shown in lists and chips.
  IconData get icon => switch (this) {
    ServiceType.oil => Icons.water_drop_outlined,
    ServiceType.oilFilter => Icons.filter_alt_outlined,
    ServiceType.airFilter => Icons.air,
    ServiceType.tires => Icons.tire_repair,
    ServiceType.brakes => Icons.album_outlined,
    ServiceType.battery => Icons.battery_charging_full,
    ServiceType.other => Icons.more_horiz,
  };

  /// A typical price in dinars, prefilled so logging takes one tap.
  double? get typicalCost => switch (this) {
    ServiceType.oil => 210,
    ServiceType.oilFilter => 45,
    ServiceType.airFilter => 60,
    ServiceType.tires => 1400,
    ServiceType.brakes => 320,
    ServiceType.battery => 450,
    ServiceType.other => null,
  };
}

/// Translated names of the oil grades.
extension OilTypeUi on OilType {
  /// The translated name, such as "Semi-synthetic".
  String label(AppLocalizations l10n) => switch (this) {
    OilType.mineral => l10n.oilMineral,
    OilType.semiSynthetic => l10n.oilSemiSynthetic,
    OilType.synthetic => l10n.oilSynthetic,
  };
}
