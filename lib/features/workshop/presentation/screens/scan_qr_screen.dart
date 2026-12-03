import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sayarti/core/format/app_format.dart';
import 'package:sayarti/core/l10n/l10n.dart';
import 'package:sayarti/core/result/failure.dart';
import 'package:sayarti/core/result/result.dart';
import 'package:sayarti/core/router/routes.dart';
import 'package:sayarti/core/theme/status_colors.dart';
import 'package:sayarti/core/widgets/failure_text.dart';
import 'package:sayarti/core/widgets/state_views.dart';
import 'package:sayarti/features/workshop/domain/entities/qr_redemption.dart';
import 'package:sayarti/features/workshop/presentation/providers/workshop_providers.dart';
import 'package:sayarti/features/workshop/presentation/widgets/viewfinder.dart';

/// The workshop scans or types the owner's code (WS-02).
///
/// A valid code opens the add-service form for that one car; an expired,
/// used or unknown code shows why it was rejected.
class ScanQrScreen extends ConsumerStatefulWidget {
  /// Creates the screen; [initialCode] fills in the code without checking it.
  const new({this.initialCode, super.key});

  /// A code to fill in, such as one passed from the owner's QR screen.
  final String? initialCode;

  @override
  ConsumerState<ScanQrScreen> createState() => _ScanQrScreenState();
}

class _ScanQrScreenState extends ConsumerState<ScanQrScreen> {
  late final TextEditingController _code = TextEditingController(
    text: widget.initialCode,
  );
  Failure? _error;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _check(Future<Result<QrRedemption>> Function() action) async {
    FocusScope.of(context).unfocus();
    setState(() => _error = null);
    final router = GoRouter.of(context);
    final result = await action();
    if (!mounted) return;
    final l10n = context.l10n;
    switch (result) {
      case Ok(:final value):
        showMessage(context, l10n.workshopCodeOk);
        await router.pushReplacement<void>(
          Routes.addService(value.car.id, token: value.code),
        );
      case Err(:final failure):
        setState(() => _error = failure);
        showMessage(context, failure.message(l10n, context.fmt));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final controller = ref.read(scanControllerProvider.notifier);
    final checking = ref.watch(scanControllerProvider).isLoading;
    final error = _error;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.workshopScan)),
      body: ListView(
        padding: const EdgeInsetsDirectional.fromSTEB(24, 8, 24, 32),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 280),
              child: const AspectRatio(aspectRatio: 1, child: Viewfinder()),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            l10n.workshopPoint,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: checking ? null : () => _check(controller.simulateScan),
            icon: const Icon(Icons.qr_code_scanner),
            label: Text(l10n.workshopSimulate),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              const Expanded(child: Divider()),
              Padding(
                padding: const EdgeInsetsDirectional.symmetric(horizontal: 12),
                child: Text(l10n.authOr, style: theme.textTheme.bodySmall),
              ),
              const Expanded(child: Divider()),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _code,
            enabled: !checking,
            textCapitalization: TextCapitalization.characters,
            textInputAction: TextInputAction.done,
            autocorrect: false,
            decoration: InputDecoration(
              hintText: l10n.workshopManualHint,
              prefixIcon: const Icon(Icons.keyboard_outlined),
            ),
            onSubmitted: (text) => _check(() => controller.redeem(text)),
          ),
          const SizedBox(height: 12),
          FilledButton.tonal(
            onPressed: checking
                ? null
                : () => _check(() => controller.redeem(_code.text)),
            child: Text(l10n.workshopCheck),
          ),
          if (checking) ...[
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                const SizedBox(width: 12),
                Text(l10n.workshopChecking),
              ],
            ),
          ],
          if (error != null && !checking) ...[
            const SizedBox(height: 16),
            _ErrorBox(message: error.message(l10n, context.fmt)),
          ],
        ],
      ),
    );
  }
}

/// Why the code was rejected, in the critical colours.
class _ErrorBox extends StatelessWidget {
  const new({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = context.statusColors;
    return Container(
      padding: const EdgeInsetsDirectional.all(12),
      decoration: BoxDecoration(
        color: colors.criticalContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline, color: colors.critical),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: colors.critical,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
