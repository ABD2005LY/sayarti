import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sayarti/core/time/today_provider.dart';
import 'package:sayarti/features/garage/presentation/providers/garage_providers.dart';
import 'package:sayarti/features/maintenance/presentation/providers/maintenance_providers.dart';
import 'package:sayarti/features/reports/domain/entities/spending_summary.dart';
import 'package:sayarti/features/reports/domain/usecases/summarize_spending.dart';

/// The period and car the reports screen shows.
class ReportFilter {
  /// Creates a filter; a null [carId] means all cars.
  const new({this.months = 6, this.carId});

  /// 6 or 12 months (REP-01).
  final int months;

  /// One car, or null for all cars.
  final String? carId;
}

/// The current report filter.
final reportFilterProvider =
    NotifierProvider<ReportFilterController, ReportFilter>(
      ReportFilterController.new,
    );

/// The spending summary for the current filter (REP-01).
final spendingProvider = Provider<AsyncValue<SpendingSummary>>((ref) {
  final filter = ref.watch(reportFilterProvider);
  final cars = ref.watch(carsProvider);
  final services = ref.watch(ownerServicesProvider);
  if (cars.hasError) return AsyncError(cars.error!, cars.stackTrace!);
  if (!cars.hasValue || !services.hasValue) return const AsyncLoading();
  final carId = filter.carId;
  final selectedCars = [
    for (final car in cars.requireValue)
      if (carId == null || car.id == carId) car,
  ];
  return AsyncData(
    const SummarizeSpending()(
      services: [
        for (final s in services.requireValue)
          if (carId == null || s.carId == carId) s,
      ],
      cars: selectedCars,
      months: filter.months,
      today: ref.watch(todayProvider),
    ),
  );
});

/// View model of the filters on the reports screen.
class ReportFilterController extends Notifier<ReportFilter> {
  @override
  ReportFilter build() => const ReportFilter();

  /// Shows the last [months] months.
  void setMonths(int months) =>
      state = ReportFilter(months: months, carId: state.carId);

  /// Shows one car, or all cars when [carId] is null.
  void setCar(String? carId) =>
      state = ReportFilter(months: state.months, carId: carId);
}
