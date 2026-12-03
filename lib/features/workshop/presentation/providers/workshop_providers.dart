import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:sayarti/core/result/failure.dart';
import 'package:sayarti/core/result/result.dart';
import 'package:sayarti/core/time/today_provider.dart';
import 'package:sayarti/features/auth/presentation/providers/session_controller.dart';
import 'package:sayarti/features/maintenance/domain/entities/service_entry.dart';
import 'package:sayarti/features/workshop/data/workshop_providers.dart';
import 'package:sayarti/features/workshop/domain/entities/qr_redemption.dart';
import 'package:sayarti/features/workshop/domain/entities/qr_token.dart';
import 'package:sayarti/features/workshop/domain/entities/workshop_customer.dart';
import 'package:sayarti/features/workshop/domain/usecases/rank_customers.dart';

/// The cars this workshop has serviced, live (WS-03).
final workshopCustomersProvider = StreamProvider<List<WorkshopCustomer>>((ref) {
  final user = ref.watch(sessionProvider);
  if (user == null) return Stream.value(const []);
  return ref.watch(workshopRepositoryProvider).watchCustomers(user.id);
});

/// Whether the customer list shows only those due soon.
final dueSoonOnlyProvider = NotifierProvider<DueSoonOnly, bool>(
  DueSoonOnly.new,
);

/// The customers ranked by urgency, with the current filter (WS-03).
final rankedCustomersProvider = Provider<AsyncValue<List<RankedCustomer>>>((
  ref,
) {
  final customers = ref.watch(workshopCustomersProvider);
  return customers.whenData(
    (list) => const RankCustomers()(
      list,
      ref.watch(todayProvider),
      dueSoonOnly: ref.watch(dueSoonOnlyProvider),
    ),
  );
});

/// The services this workshop added today.
final workshopTodayProvider = StreamProvider<List<ServiceEntry>>((ref) {
  final user = ref.watch(sessionProvider);
  if (user == null) return Stream.value(const []);
  return ref
      .watch(workshopRepositoryProvider)
      .watchAddedOn(user.id, ref.watch(todayProvider));
});

/// A fresh QR token for one car, created when the screen opens (WS-01).
final AsyncNotifierProviderFamily<ShowQrController, QrToken, String>
showQrControllerProvider = AsyncNotifierProvider.autoDispose
    .family<ShowQrController, QrToken, String>(ShowQrController.new);

/// Checking a scanned or typed code (WS-02); the state shows progress.
final NotifierProvider<ScanController, AsyncValue<void>>
scanControllerProvider =
    NotifierProvider.autoDispose<ScanController, AsyncValue<void>>(
      ScanController.new,
    );

/// View model of the "due soon" filter.
class DueSoonOnly extends Notifier<bool> {
  @override
  bool build() => false;

  /// Shows every customer.
  void showAll() => state = false;

  /// Shows only customers due soon or overdue.
  void showDueSoon() => state = true;
}

/// View model of the show-QR screen.
class ShowQrController extends AsyncNotifier<QrToken> {
  /// Creates the view model for [carId].
  new(this.carId);

  /// The car the code unlocks.
  final String carId;

  @override
  Future<QrToken> build() async {
    final user = ref.read(sessionProvider);
    if (user == null) throw const PermissionFailure();
    final result = await ref
        .read(qrTokenRepositoryProvider)
        .createToken(carId: carId, ownerId: user.id);
    return switch (result) {
      Ok(:final value) => value,
      Err(:final failure) => throw failure,
    };
  }

  /// Replaces an expired code with a new one.
  Future<void> renew() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(build);
  }
}

/// View model of the scan screen.
class ScanController extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  /// Redeems a scanned or typed [code] for the signed-in workshop.
  Future<Result<QrRedemption>> redeem(String code) async {
    final user = ref.read(sessionProvider);
    if (user == null) return const Err(PermissionFailure());
    state = const AsyncLoading();
    final result = await ref
        .read(qrTokenRepositoryProvider)
        .redeem(code, user.id);
    if (ref.mounted) state = const AsyncData(null);
    return result;
  }

  /// Stands in for the camera in the demo: reads the code the owner's
  /// phone is showing, if any.
  Future<Result<QrRedemption>> simulateScan() async {
    final token = ref.read(qrTokenRepositoryProvider).latestActiveToken();
    if (token == null) return const Err(NoActiveTokenFailure());
    return await redeem(token.code);
  }
}
