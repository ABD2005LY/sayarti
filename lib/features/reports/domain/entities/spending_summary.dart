import 'package:sayarti/features/maintenance/domain/entities/service_type.dart';

/// Money spent in one calendar month.
class MonthTotal {
  /// Creates a month total; [month] is the first day of the month.
  const new({required this.month, required this.total});

  /// The first day of the month.
  final DateTime month;

  /// Dinars spent in the month.
  final double total;
}

/// Money spent on one service type.
class TypeTotal {
  /// Creates a type total.
  const new({required this.type, required this.total});

  /// The service type.
  final ServiceType type;

  /// Dinars spent on it.
  final double total;
}

/// What the owner spent in a period (REP-01).
class SpendingSummary {
  /// Creates a summary.
  const new({
    required this.total,
    required this.count,
    required this.monthly,
    required this.byType,
    this.perKm,
  });

  /// Dinars spent in the period.
  final double total;

  /// Number of services in the period.
  final int count;

  /// Dinars per kilometre driven; null when no distance is known.
  final double? perKm;

  /// One entry per month of the period, oldest first, including empty months.
  final List<MonthTotal> monthly;

  /// Totals per service type, largest first; types with no spending are left
  /// out.
  final List<TypeTotal> byType;

  /// The month with the highest spending, or null when nothing was spent.
  MonthTotal? get peak {
    MonthTotal? best;
    for (final month in monthly) {
      if (month.total > 0 && (best == null || month.total > best.total)) {
        best = month;
      }
    }
    return best;
  }
}
