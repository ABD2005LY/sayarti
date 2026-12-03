import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:sayarti/core/result/failure.dart';
import 'package:sayarti/core/result/result.dart';
import 'package:sayarti/features/auth/domain/entities/app_user.dart';
import 'package:sayarti/features/auth/presentation/providers/session_controller.dart';
import 'package:sayarti/features/garage/presentation/providers/garage_providers.dart';
import 'package:sayarti/features/maintenance/data/maintenance_providers.dart';
import 'package:sayarti/features/maintenance/domain/entities/service_author.dart';
import 'package:sayarti/features/maintenance/domain/entities/service_draft.dart';
import 'package:sayarti/features/maintenance/domain/entities/service_entry.dart';

/// The service history of one car, newest first (MAINT-02).
final StreamProviderFamily<List<ServiceEntry>, String> carServicesProvider =
    StreamProvider.family<List<ServiceEntry>, String>(
      (ref, carId) => ref.watch(serviceRepositoryProvider).watchServices(carId),
    );

/// The services of all the owner's cars, for reminders and reports.
final ownerServicesProvider = StreamProvider<List<ServiceEntry>>((ref) {
  final cars = ref.watch(carsProvider).value ?? const [];
  return ref.watch(serviceRepositoryProvider).watchServicesOfCars([
    for (final car in cars) car.id,
  ]);
});

/// Saving the add-service form (MAINT-01, WS-02); the state shows progress.
final NotifierProvider<AddServiceController, AsyncValue<void>>
addServiceControllerProvider =
    NotifierProvider.autoDispose<AddServiceController, AsyncValue<void>>(
      AddServiceController.new,
    );

/// View model of the add-service screen, for owners and workshops.
class AddServiceController extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  /// Saves a draft that already passed `ValidateService`.
  ///
  /// A workshop passes the redeemed QR [token]; the record is then labelled
  /// with the workshop's name (MAINT-02).
  Future<Result<ServiceEntry>> submit(
    String carId,
    ServiceDraft draft, {
    String? token,
  }) async {
    final user = ref.read(sessionProvider);
    if (user == null) return const Err(PermissionFailure());
    final author = ServiceAuthor(
      kind: user.role == UserRole.workshop
          ? AuthorKind.workshop
          : AuthorKind.owner,
      id: user.id,
      name: user.displayName,
    );
    state = const AsyncLoading();
    final result = await ref
        .read(serviceRepositoryProvider)
        .addService(carId, draft, author, token: token);
    if (ref.mounted) state = const AsyncData(null);
    return result;
  }

  /// Removes a record just saved, for the snack bar's undo action.
  Future<Result<void>> undo(String serviceId) =>
      ref.read(serviceRepositoryProvider).deleteService(serviceId);
}
