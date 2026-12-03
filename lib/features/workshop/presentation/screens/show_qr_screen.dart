import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:sayarti/core/demo/demo_ids.dart';
import 'package:sayarti/core/format/app_format.dart';
import 'package:sayarti/core/l10n/l10n.dart';
import 'package:sayarti/core/result/failure.dart';
import 'package:sayarti/core/router/routes.dart';
import 'package:sayarti/core/theme/status_colors.dart';
import 'package:sayarti/core/widgets/failure_text.dart';
import 'package:sayarti/core/widgets/state_views.dart';
import 'package:sayarti/features/auth/presentation/providers/session_controller.dart';
import 'package:sayarti/features/garage/presentation/providers/garage_providers.dart';
import 'package:sayarti/features/workshop/domain/entities/qr_token.dart';
import 'package:sayarti/features/workshop/presentation/providers/workshop_providers.dart';

/// The owner's one-time QR code for a car (WS-01).
///
/// A new code is created each time the screen opens; it works once and
/// expires after ten minutes, so the countdown tells the owner how long the
/// mechanic has to scan it.
class ShowQrScreen extends ConsumerWidget {
  /// Creates the screen for [carId].
  const new({required this.carId, super.key});

  /// The car the code unlocks.
  final String carId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = showQrControllerProvider(carId);
    final token = ref.watch(provider);
    final l10n = context.l10n;

    final Widget body;
    if (token.isLoading) {
      body = _Creating(message: l10n.qrCreating);
    } else if (token.hasError) {
      final error = token.error;
      body = ErrorStateView(
        failure: error is Failure ? error : const UnknownFailure(),
        onRetry: () => ref.read(provider.notifier).renew(),
      );
    } else {
      body = _QrBody(
        carId: carId,
        token: token.requireValue,
        onRenew: () => ref.read(provider.notifier).renew(),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.carShowQr)),
      body: body,
    );
  }
}

/// The waiting state while the code is created.
class _Creating extends StatelessWidget {
  const new({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const CircularProgressIndicator(),
        const SizedBox(height: 16),
        Text(message, style: Theme.of(context).textTheme.bodyLarge),
      ],
    ),
  );
}

/// The code, its countdown and the demo shortcut to the workshop phone.
class _QrBody extends ConsumerStatefulWidget {
  const new({required this.carId, required this.token, required this.onRenew});

  final String carId;
  final QrToken token;
  final VoidCallback onRenew;

  @override
  ConsumerState<_QrBody> createState() => _QrBodyState();
}

class _QrBodyState extends ConsumerState<_QrBody> {
  late final Timer _ticker;
  bool _switching = false;

  @override
  void initState() {
    super.initState();
    // The countdown is the only thing that changes, once a second.
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker.cancel();
    super.dispose();
  }

  Future<void> _continueAsWorkshop() async {
    final router = GoRouter.of(context);
    final code = widget.token.code;
    setState(() => _switching = true);
    final failure = await ref
        .read(sessionProvider.notifier)
        .signInAsDemo(DemoIds.hamza);
    if (!mounted) {
      // Signing in as the workshop sends the router away from this owner
      // screen, so this state may already be gone; the scanner still opens.
      if (failure == null) router.go(Routes.scan(code: code));
      return;
    }
    setState(() => _switching = false);
    if (failure != null) {
      showMessage(context, failure.message(context.l10n, context.fmt));
      return;
    }
    router.go(Routes.scan(code: code));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = context.statusColors;
    final remaining = widget.token.remainingAt(DateTime.now());
    final expired = remaining == Duration.zero;
    final car = ref.watch(carProvider(widget.carId)).value;

    return ListView(
      padding: const EdgeInsetsDirectional.fromSTEB(24, 8, 24, 32),
      children: [
        Text(
          l10n.qrTitle,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        if (car != null) ...[
          const SizedBox(height: 4),
          Text(
            car.name,
            style: theme.textTheme.titleMedium?.copyWith(
              color: theme.colorScheme.primary,
            ),
          ),
        ],
        const SizedBox(height: 8),
        Text(
          l10n.qrBody,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 24),
        Center(
          child: AnimatedOpacity(
            opacity: expired ? 0.15 : 1,
            duration: const Duration(milliseconds: 300),
            child: _QrCard(code: widget.token.code, label: l10n.qrManual),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          l10n.qrManual,
          textAlign: TextAlign.center,
          style: theme.textTheme.labelLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 4),
        SelectableText(
          widget.token.code,
          textAlign: TextAlign.center,
          // Codes are Latin letters and digits; reading them right to left
          // in Arabic would swap the two halves around the dash.
          textDirection: TextDirection.ltr,
          style: theme.textTheme.headlineMedium?.copyWith(
            fontFamily: 'monospace',
            fontWeight: FontWeight.w700,
            letterSpacing: 6,
            decoration: expired ? TextDecoration.lineThrough : null,
          ),
        ),
        const SizedBox(height: 24),
        if (expired) ...[
          Container(
            padding: const EdgeInsetsDirectional.all(12),
            decoration: BoxDecoration(
              color: colors.criticalContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(Icons.timer_off_outlined, color: colors.critical),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    l10n.qrExpired,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: colors.critical,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: widget.onRenew,
            icon: const Icon(Icons.refresh),
            label: Text(l10n.qrNew),
          ),
        ] else ...[
          _Countdown(remaining: remaining, label: l10n.qrExpiresIn),
          const SizedBox(height: 24),
          TextButton.icon(
            onPressed: _switching ? null : _continueAsWorkshop,
            icon: _switching
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.store_outlined),
            label: Text(l10n.qrContinueWorkshop),
          ),
        ],
      ],
    );
  }
}

/// The QR image on its card.
class _QrCard extends StatelessWidget {
  const new({required this.code, required this.label});

  final String code;
  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsetsDirectional.all(16),
    decoration: BoxDecoration(
      // Fixed white and black on purpose, even in the dark theme: many
      // scanners cannot read an inverted (light-on-dark) QR code.
      color: Colors.white,
      borderRadius: BorderRadius.circular(24),
      border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
    ),
    child: QrImageView(
      data: code,
      size: 220,
      padding: EdgeInsets.zero,
      backgroundColor: Colors.white,
      semanticsLabel: '$label $code',
    ),
  );
}

/// The time left before the code expires, as text and as a bar.
class _Countdown extends StatelessWidget {
  const new({required this.remaining, required this.label});

  final Duration remaining;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final minutes = remaining.inMinutes.toString().padLeft(2, '0');
    final seconds = (remaining.inSeconds % 60).toString().padLeft(2, '0');
    final share = remaining.inSeconds / QrToken.lifetime.inSeconds;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(Icons.timer_outlined, color: theme.colorScheme.primary),
            const SizedBox(width: 8),
            Expanded(child: Text(label, style: theme.textTheme.bodyLarge)),
            Text(
              '$minutes:$seconds',
              textDirection: TextDirection.ltr,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: share.clamp(0, 1),
            minHeight: 8,
          ),
        ),
      ],
    );
  }
}
