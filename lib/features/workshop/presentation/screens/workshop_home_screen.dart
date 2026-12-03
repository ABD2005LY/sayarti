import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sayarti/core/format/app_format.dart';
import 'package:sayarti/core/l10n/l10n.dart';
import 'package:sayarti/core/router/routes.dart';
import 'package:sayarti/core/theme/status_colors.dart';
import 'package:sayarti/core/widgets/state_views.dart';
import 'package:sayarti/features/auth/presentation/providers/session_controller.dart';
import 'package:sayarti/features/garage/presentation/providers/garage_providers.dart';
import 'package:sayarti/features/maintenance/domain/entities/service_entry.dart';
import 'package:sayarti/features/maintenance/presentation/widgets/service_type_ui.dart';
import 'package:sayarti/features/maintenance/presentation/widgets/status_pill.dart';
import 'package:sayarti/features/workshop/domain/usecases/rank_customers.dart';
import 'package:sayarti/features/workshop/presentation/providers/workshop_providers.dart';

/// The workshop's home: scan a customer's code, today's records and the
/// customers who are due soon (WS-02, WS-03).
class WorkshopHomeScreen extends ConsumerWidget {
  /// Creates the screen.
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final user = ref.watch(sessionProvider);
    final dueSoonOnly = ref.watch(dueSoonOnlyProvider);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Flexible(
              child: Text(
                user?.displayName ?? '',
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            // Both shrink on a narrow phone, so a long workshop name and
            // "Waiting for verification" never push past the profile button.
            Flexible(child: _VerifiedBadge(verified: user?.verified ?? false)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_outline),
            tooltip: l10n.tabProfile,
            onPressed: () => context.push(Routes.workshopProfile),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 32),
        children: [
          FilledButton.icon(
            onPressed: () => context.push(Routes.workshopScan),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(64),
            ),
            icon: const Icon(Icons.qr_code_scanner),
            label: Text(l10n.workshopScan),
          ),
          SectionHeader(l10n.workshopToday),
          const _TodayList(),
          SectionHeader(l10n.workshopCustomers),
          SegmentedButton<bool>(
            segments: [
              ButtonSegment(value: false, label: Text(l10n.workshopFilterAll)),
              ButtonSegment(value: true, label: Text(l10n.workshopFilterSoon)),
            ],
            selected: {dueSoonOnly},
            onSelectionChanged: (selection) {
              final filter = ref.read(dueSoonOnlyProvider.notifier);
              if (selection.first) {
                filter.showDueSoon();
              } else {
                filter.showAll();
              }
            },
          ),
          const SizedBox(height: 12),
          const _CustomerList(),
        ],
      ),
    );
  }
}

/// "Verified workshop" or "Waiting for verification" next to the name.
class _VerifiedBadge extends StatelessWidget {
  const new({required this.verified});

  final bool verified;

  @override
  Widget build(BuildContext context) {
    final colors = context.statusColors;
    final foreground = verified ? colors.good : colors.warning;
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: 8,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: verified ? colors.goodContainer : colors.warningContainer,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            verified ? Icons.verified : Icons.hourglass_top,
            size: 16,
            color: foreground,
          ),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              verified
                  ? context.l10n.workshopVerified
                  : context.l10n.workshopUnverified,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelSmall
                  ?.copyWith(color: foreground, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

/// The records this workshop added today.
class _TodayList extends ConsumerWidget {
  const new();

  @override
  Widget build(BuildContext context, WidgetRef ref) => AsyncValueView(
    value: ref.watch(workshopTodayProvider),
    data: (services) => Card(
      child: services.isEmpty
          ? Padding(
              padding: const EdgeInsetsDirectional.all(16),
              child: Text(
                context.l10n.workshopTodayEmpty,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            )
          : Column(
              children: [
                for (final (index, service) in services.indexed) ...[
                  if (index > 0) const Divider(height: 1, indent: 72),
                  _TodayTile(service),
                ],
              ],
            ),
    ),
  );
}

/// One record added today: type, car, odometer and cost.
class _TodayTile extends ConsumerWidget {
  const new(this.service);

  final ServiceEntry service;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final fmt = context.fmt;
    final scheme = Theme.of(context).colorScheme;
    final car = ref.watch(carProvider(service.carId)).value;
    final km = l10n.kmValue(fmt.km(service.km));
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: scheme.primaryContainer,
        child: Icon(service.type.icon, color: scheme.onPrimaryContainer),
      ),
      title: Text(service.type.label(l10n)),
      subtitle: Text(car == null ? km : '${car.name} · $km'),
      trailing: Text(
        l10n.moneyValue(fmt.money(service.cost)),
        style: Theme.of(context).textTheme.titleSmall,
      ),
    );
  }
}

/// The customers, most urgent first.
class _CustomerList extends ConsumerWidget {
  const new();

  @override
  Widget build(BuildContext context, WidgetRef ref) => AsyncValueView(
    value: ref.watch(rankedCustomersProvider),
    data: (customers) => customers.isEmpty
        ? Padding(
            padding: const EdgeInsetsDirectional.symmetric(vertical: 24),
            child: Text(
              context.l10n.workshopCustomersEmpty,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          )
        : Column(
            children: [
              for (final customer in customers)
                Padding(
                  padding: const EdgeInsetsDirectional.only(bottom: 12),
                  child: _CustomerCard(customer),
                ),
            ],
          ),
  );
}

/// One customer's car, its next oil change and a call button.
class _CustomerCard extends StatelessWidget {
  const new(this.ranked);

  final RankedCustomer ranked;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fmt = context.fmt;
    final theme = Theme.of(context);
    final customer = ranked.customer;
    final status = ranked.oilStatus;
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final oilText = status == null
        ? l10n.garageNoOil
        : dueText(
            context,
            level: status.level,
            daysLeft: status.daysLeft,
            kmLeft: status.kmLeft,
          );

    return Card(
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(16, 16, 8, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: theme.colorScheme.primaryContainer,
                  child: Icon(
                    Icons.directions_car,
                    color: theme.colorScheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        customer.car.name,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        '${customer.ownerName} · ${customer.car.plate}',
                        style: muted,
                      ),
                    ],
                  ),
                ),
                if (status != null)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 8),
                    child: StatusPill(status.level),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              status == null ? oilText : '${l10n.garageNextOil}: $oilText',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: status == null
                    ? theme.colorScheme.onSurfaceVariant
                    : status.level.foreground(context.statusColors),
                fontWeight: FontWeight.w600,
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.workshopLastVisit(fmt.date(customer.lastVisit)),
                    style: muted,
                  ),
                ),
                TextButton.icon(
                  onPressed: () => showMessage(
                    context,
                    l10n.workshopCalling(customer.ownerName),
                  ),
                  icon: const Icon(Icons.call),
                  label: Text(l10n.workshopCall),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
