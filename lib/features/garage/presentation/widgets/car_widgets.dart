import 'package:material_ui/material_ui.dart';
import 'package:sayarti/core/l10n/l10n.dart';
import 'package:sayarti/core/theme/status_colors.dart';
import 'package:sayarti/features/garage/domain/entities/document_status.dart';
import 'package:sayarti/features/maintenance/domain/entities/due_status.dart';
import 'package:sayarti/features/maintenance/presentation/widgets/status_pill.dart';

/// The square car icon at the start of a car card.
class CarAvatar extends StatelessWidget {
  /// Creates the avatar.
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Icon(Icons.directions_car, color: scheme.onPrimaryContainer),
    );
  }
}

/// A licence plate drawn as a small outlined tag.
class PlateTag extends StatelessWidget {
  /// Creates the tag for [plate].
  const new(this.plate, {super.key});

  /// The plate text.
  final String plate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHigh,
        border: Border.all(color: theme.colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(6),
      ),
      // Plates are Latin digits and dashes; keep them left to right in Arabic.
      child: Text(
        plate,
        textDirection: TextDirection.ltr,
        style: theme.textTheme.labelLarge?.copyWith(
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}

/// A chip showing how soon insurance or registration expires (REM-02).
class DocumentChip extends StatelessWidget {
  /// Creates the chip for [document] with its [status].
  const new({required this.document, required this.status, super.key});

  /// Which document.
  final CarDocument document;

  /// How close it is to expiry.
  final DocumentStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = context.statusColors;
    // A document far from expiry needs no attention, so it stays neutral.
    final calm = status.level == DueLevel.onTrack;
    final foreground = calm
        ? theme.colorScheme.onSurfaceVariant
        : status.level.foreground(colors);
    final background = calm
        ? theme.colorScheme.surfaceContainerHigh
        : status.level.background(colors);
    final name = switch (document) {
      CarDocument.insurance => l10n.garageInsurance,
      CarDocument.registration => l10n.garageRegistration,
    };
    final when = status.daysLeft < 0
        ? l10n.docExpired
        : l10n.docInDays('${status.daysLeft}');
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: 12,
        vertical: 8,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(documentIcon(document), size: 18, color: foreground),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              '$name · $when',
              style: theme.textTheme.labelLarge?.copyWith(
                color: foreground,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The icon of a car document.
IconData documentIcon(CarDocument document) => switch (document) {
  CarDocument.insurance => Icons.shield_outlined,
  CarDocument.registration => Icons.description_outlined,
};
