import 'package:sayarti/features/maintenance/domain/entities/due_status.dart';
import 'package:sayarti/features/maintenance/domain/entities/lead_time.dart';
import 'package:sayarti/features/maintenance/domain/usecases/evaluate_due_status.dart';
import 'package:sayarti/features/workshop/domain/entities/workshop_customer.dart';

/// A customer with the status of their next oil change.
class RankedCustomer {
  /// Creates an entry.
  const new({required this.customer, this.oilStatus});

  /// The customer.
  final WorkshopCustomer customer;

  /// The next oil change; null when none was ever recorded.
  final DueStatus? oilStatus;

  /// The urgency used for sorting and the "due soon" filter.
  DueLevel get level => oilStatus?.level ?? DueLevel.onTrack;
}

/// Sorts a workshop's customers by how soon they are due (WS-03).
///
/// Most urgent first, so the workshop calls the customers who need it; ties
/// go to the fewest days left.
class RankCustomers {
  /// Creates the use case.
  const new({this._evaluate = const EvaluateDueStatus()});

  final EvaluateDueStatus _evaluate;

  /// Returns [customers] ranked on [today]; with [dueSoonOnly], only those
  /// due soon or overdue.
  List<RankedCustomer> call(
    List<WorkshopCustomer> customers,
    DateTime today, {
    bool dueSoonOnly = false,
    LeadTime lead = const LeadTime(),
  }) {
    final ranked = [
      for (final customer in customers)
        RankedCustomer(
          customer: customer,
          oilStatus: switch (customer.lastOilChange) {
            final oil? => _evaluate(oil, customer.car.usage, today, lead: lead),
            null => null,
          },
        ),
    ];
    final filtered = dueSoonOnly
        ? ranked.where((c) => c.level != DueLevel.onTrack).toList()
        : ranked;
    return filtered..sort((a, b) {
      final byLevel = b.level.index.compareTo(a.level.index);
      if (byLevel != 0) return byLevel;
      final aDays = a.oilStatus?.daysLeft ?? 1 << 20;
      final bDays = b.oilStatus?.daysLeft ?? 1 << 20;
      return aDays.compareTo(bDays);
    });
  }
}
