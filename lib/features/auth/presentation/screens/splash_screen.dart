import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sayarti/core/l10n/l10n.dart';
import 'package:sayarti/core/router/routes.dart';
import 'package:sayarti/features/auth/presentation/providers/session_controller.dart';

/// The first frame while the app starts and the session is checked.
///
/// It moves on by itself: to the home of a signed-in user, to sign-in when
/// onboarding was already shown, otherwise to onboarding.
class SplashScreen extends ConsumerStatefulWidget {
  /// Creates the screen.
  const new({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  // Long enough to read the tagline, short enough to keep the whole start
  // under the two-second budget of NFR-PERF-01.
  static const Duration _hold = Duration(milliseconds: 1600);

  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(_hold, _continue);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _continue() {
    _timer?.cancel();
    if (!mounted) return;
    final role = ref.read(sessionProvider)?.role;
    final String next;
    if (role != null) {
      next = Routes.homeFor(role);
    } else if (ref.read(onboardingSeenProvider)) {
      next = Routes.signIn;
    } else {
      next = Routes.onboarding;
    }
    context.go(next);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Scaffold(
      backgroundColor: scheme.primary,
      body: SafeArea(
        child: Stack(
          children: [
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 112,
                    height: 112,
                    decoration: BoxDecoration(
                      color: scheme.onPrimary,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.speed, size: 72, color: scheme.primary),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    l10n.appName,
                    style: theme.textTheme.displaySmall?.copyWith(
                      color: scheme.onPrimary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Padding(
                    padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: 32,
                    ),
                    child: Text(
                      l10n.splashTagline,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: scheme.onPrimary.withValues(alpha: 0.85),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Align(
              alignment: AlignmentDirectional.topEnd,
              child: Padding(
                padding: const EdgeInsetsDirectional.all(8),
                child: TextButton(
                  style: TextButton.styleFrom(
                    foregroundColor: scheme.onPrimary,
                    minimumSize: const Size(64, 48),
                  ),
                  onPressed: _continue,
                  child: Text(l10n.actionSkip),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
