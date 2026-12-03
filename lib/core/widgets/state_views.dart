import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sayarti/core/format/app_format.dart';
import 'package:sayarti/core/l10n/l10n.dart';
import 'package:sayarti/core/result/failure.dart';
import 'package:sayarti/core/widgets/failure_text.dart';

/// Renders an [AsyncValue] with the same loading and error states everywhere.
///
/// Every list screen handles loading, data and error the same way
/// (architecture, section 3.8); only the data builder differs per screen.
class AsyncValueView<T> extends StatelessWidget {
  /// Creates the view; [onRetry] adds a retry button to the error state.
  const new({required this.value, required this.data, this.onRetry, super.key});

  /// The value to render.
  final AsyncValue<T> value;

  /// Builds the screen content once the value is available.
  final Widget Function(T data) data;

  /// Called when the user taps retry on the error state.
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    // A provider that reloads keeps its previous value; show it rather than
    // flashing a spinner.
    final current = value;
    if (current.hasValue) return data(current.requireValue);
    if (current.hasError) {
      final error = current.error;
      return ErrorStateView(
        failure: error is Failure ? error : const UnknownFailure(),
        onRetry: onRetry,
      );
    }
    return const Center(child: CircularProgressIndicator());
  }
}

/// A centred message with an icon and an optional action.
class EmptyStateView extends StatelessWidget {
  /// Creates the view.
  const new({
    required this.icon,
    required this.title,
    this.body,
    this.action,
    super.key,
  });

  /// The illustration icon.
  final IconData icon;

  /// The main line.
  final String title;

  /// An optional explanation under the title.
  final String? body;

  /// An optional button, such as "Add your first car".
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 36,
              backgroundColor: theme.colorScheme.primaryContainer,
              child: Icon(
                icon,
                size: 36,
                color: theme.colorScheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: theme.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            if (body != null) ...[
              const SizedBox(height: 8),
              Text(
                body!,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ],
            if (action != null) ...[const SizedBox(height: 20), action!],
          ],
        ),
      ),
    );
  }
}

/// The error state: a translated message and a retry button.
class ErrorStateView extends StatelessWidget {
  /// Creates the view for [failure].
  const new({required this.failure, this.onRetry, super.key});

  /// What went wrong.
  final Failure failure;

  /// Called when the user taps retry; the button is hidden when null.
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => EmptyStateView(
    icon: Icons.error_outline,
    title: failure.message(context.l10n, context.fmt),
    action: onRetry == null
        ? null
        : FilledButton.tonalIcon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: Text(context.l10n.actionRetry),
          ),
  );
}

/// A small heading above a group of cards or list items.
class SectionHeader extends StatelessWidget {
  /// Creates the heading; [trailing] sits at the end of the line.
  const new(this.title, {this.trailing, super.key});

  /// The heading text.
  final String title;

  /// An optional widget at the end, such as a filter.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.only(top: 20, bottom: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: theme.textTheme.titleSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

/// Shows [message] in a floating snack bar, replacing any visible one.
void showMessage(
  BuildContext context,
  String message, {
  SnackBarAction? action,
}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message), action: action));
}
