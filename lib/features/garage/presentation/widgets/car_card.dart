import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sayarti/core/format/app_format.dart';
import 'package:sayarti/core/l10n/l10n.dart';
import 'package:sayarti/core/router/routes.dart';
import 'package:sayarti/core/theme/status_colors.dart';
import 'package:sayarti/core/time/today_provider.dart';
import 'package:sayarti/features/garage/domain/entities/car.dart';
import 'package:sayarti/features/garage/domain/entities/document_status.dart';
import 'package:sayarti/features/garage/domain/usecases/evaluate_document_status.dart';
import 'package:sayarti/features/garage/presentation/widgets/car_widgets.dart';
import 'package:sayarti/features/maintenance/domain/entities/due_status.dart';
import 'package:sayarti/features/maintenance/domain/entities/service_type.dart';
import 'package:sayarti/features/maintenance/domain/usecases/estimate_odometer.dart';
import 'package:sayarti/features/maintenance/domain/usecases/evaluate_due_status.dart';
import 'package:sayarti/features/maintenance/domain/usecases/latest_by_type.dart';
import 'package:sayarti/features/maintenance/presentation/providers/maintenance_providers.dart';
import 'package:sayarti/features/maintenance/presentation/widgets/status_pill.dart';
import 'package:sayarti/features/settings/presentation/providers/settings_controller.dart';

/// One car on the Garage dashboard (CAR-03): estimated odometer, progress to
/// the next oil change and document status.
class CarCard extends ConsumerWidget {
  /// Creates the card for [car].
  const new(this.car, {super.key});

  /// The car shown.
  final Car car;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final fmt = context.fmt;
    final theme = Theme.of(context);
    final today = ref.watch(todayProvider);
    final lead = ref.watch(settingsProvider).leadTime;
    final services = ref.watch(carServicesProvider(car.id)).value ?? const [];

    final estimated = const EstimateOdometer()(car.usage, today);
    final lastOil = const LatestByType()(services)[ServiceType.oil];
    final oil = lastOil == null
        ? null
        : const EvaluateDueStatus()(lastOil, car.usage, today, lead: lead);
    const documents = EvaluateDocumentStatus();
    final insurance = documents(car.insuranceExpiry, today);
    final registration = documents(car.registrationExpiry, today);
    // The pill shows the most urgent of the three, so one glance at the
    // dashboard tells the owner which car needs attention.
    final worst = [
      ?oil?.level,
      insurance.level,
      registration.level,
    ].reduce((a, b) => a.index >= b.index ? a : b);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.go(Routes.car(car.id)),
        child: Padding(
          padding: const EdgeInsetsDirectional.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const CarAvatar(),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          car.name,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Text('${car.year} · '),
                            Flexible(child: PlateTag(car.plate)),
                          ],
                        ),
                      ],
                    ),
                  ),
                  StatusPill(worst),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Icon(
                    Icons.speed,
                    size: 18,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      l10n.garageEstimated,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      '≈ ${l10n.kmValue(fmt.km(estimated))}',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                      textAlign: TextAlign.end,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (oil == null)
                Text(
                  l10n.garageNoOil,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                )
              else
                _NextOil(status: oil),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  DocumentChip(
                    document: CarDocument.insurance,
                    status: insurance,
                  ),
                  DocumentChip(
                    document: CarDocument.registration,
                    status: registration,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NextOil extends StatelessWidget {
  const new({required this.status});

  final DueStatus status;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                context.l10n.garageNextOil,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                dueText(
                  context,
                  level: status.level,
                  daysLeft: status.daysLeft,
                  kmLeft: status.kmLeft,
                ),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: status.level.foreground(context.statusColors),
                  fontWeight: FontWeight.w700,
                ),
                textAlign: TextAlign.end,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        DueProgressBar(progress: status.progress, level: status.level),
      ],
    );
  }
}
