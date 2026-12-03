import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sayarti/core/l10n/l10n.dart';
import 'package:sayarti/core/router/routes.dart';
import 'package:sayarti/core/widgets/state_views.dart';
import 'package:sayarti/features/auth/presentation/providers/session_controller.dart';
import 'package:sayarti/features/garage/presentation/providers/garage_providers.dart';
import 'package:sayarti/features/garage/presentation/widgets/car_card.dart';

/// The owner's home: every car with its status at a glance (CAR-03).
class GarageScreen extends ConsumerWidget {
  /// Creates the screen.
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final user = ref.watch(sessionProvider);
    final cars = ref.watch(carsProvider);

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 72,
        title: Text(
          l10n.garageTitle,
          style: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(Routes.addCar),
        icon: const Icon(Icons.add),
        label: Text(l10n.garageAddCar),
      ),
      body: AsyncValueView(
        value: cars,
        onRetry: () => ref.invalidate(carsProvider),
        data: (list) {
          if (list.isEmpty) {
            return EmptyStateView(
              icon: Icons.directions_car_outlined,
              title: l10n.garageEmptyTitle,
              body: l10n.garageEmptyBody,
              action: FilledButton.icon(
                style: FilledButton.styleFrom(minimumSize: const Size(64, 52)),
                onPressed: () => context.push(Routes.addCar),
                icon: const Icon(Icons.add),
                label: Text(l10n.garageAddFirst),
              ),
            );
          }
          return ListView.separated(
            // Bottom padding keeps the last card clear of the button.
            padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 96),
            itemCount: list.length + 1,
            separatorBuilder: (_, _) => const SizedBox(height: 16),
            itemBuilder: (context, index) {
              if (index == 0) {
                return Text(
                  l10n.garageHello(user?.firstName ?? ''),
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                );
              }
              return CarCard(list[index - 1]);
            },
          );
        },
      ),
    );
  }
}
