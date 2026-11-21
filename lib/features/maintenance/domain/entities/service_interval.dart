import 'package:sayarti/features/maintenance/domain/entities/oil_type.dart';
import 'package:sayarti/features/maintenance/domain/entities/service_type.dart';

/// Distance and time between two services of the same type.
///
/// The values are the defaults agreed in spec MAINT-03; they are deliberately
/// conservative for a hot, dusty climate.
class ServiceInterval {
  /// Creates an interval of [km] kilometres or [months] months.
  const new({required this.months, this.km});

  /// Kilometres between services, or null when only time matters (battery).
  final int? km;

  /// Months between services.
  final int months;

  /// The interval for a [type] of service in a car using [oil], or null for
  /// [ServiceType.other], which has no schedule. See spec MAINT-03.
  static ServiceInterval? forType(ServiceType type, OilType oil) =>
      switch (type) {
        // The oil filter is changed with the oil, so it follows the oil grade.
        ServiceType.oil || ServiceType.oilFilter => switch (oil) {
          OilType.mineral => const ServiceInterval(km: 5000, months: 6),
          OilType.semiSynthetic => const ServiceInterval(km: 7000, months: 8),
          OilType.synthetic => const ServiceInterval(km: 10000, months: 12),
        },
        ServiceType.airFilter => const ServiceInterval(km: 15000, months: 12),
        ServiceType.tires => const ServiceInterval(km: 40000, months: 48),
        ServiceType.brakes => const ServiceInterval(km: 20000, months: 12),
        // Batteries age with time, not distance.
        ServiceType.battery => const ServiceInterval(months: 24),
        ServiceType.other => null,
      };
}
