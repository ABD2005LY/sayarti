import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sayarti/core/l10n/l10n.dart';
import 'package:sayarti/core/router/routes.dart';
import 'package:sayarti/features/auth/presentation/providers/session_controller.dart';

/// Three slides that explain the app before asking for an account, so the
/// sign-up request makes sense.
class OnboardingScreen extends ConsumerStatefulWidget {
  /// Creates the screen.
  const new({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _finish() {
    ref.read(onboardingSeenProvider.notifier).markSeen();
    context.go(Routes.signIn);
  }

  Future<void> _next(int pageCount) async {
    if (_page >= pageCount - 1) {
      _finish();
      return;
    }
    await _controller.nextPage(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final slides = [
      _Slide(
        icon: Icons.receipt_long,
        title: l10n.onboarding1Title,
        body: l10n.onboarding1Body,
      ),
      _Slide(
        icon: Icons.notifications_active,
        title: l10n.onboarding2Title,
        body: l10n.onboarding2Body,
      ),
      _Slide(
        icon: Icons.qr_code_2,
        title: l10n.onboarding3Title,
        body: l10n.onboarding3Body,
      ),
    ];
    final isLast = _page == slides.length - 1;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: AlignmentDirectional.topEnd,
              child: Padding(
                padding: const EdgeInsetsDirectional.all(8),
                child: TextButton(
                  style: TextButton.styleFrom(minimumSize: const Size(64, 48)),
                  onPressed: _finish,
                  child: Text(l10n.actionSkip),
                ),
              ),
            ),
            Expanded(
              child: PageView(
                controller: _controller,
                onPageChanged: (page) => setState(() => _page = page),
                children: slides,
              ),
            ),
            Semantics(
              label: l10n.onboardingPage('${_page + 1}', '${slides.length}'),
              child: ExcludeSemantics(
                child: _PageDots(count: slides.length, current: _page),
              ),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(24, 24, 24, 24),
              child: FilledButton(
                onPressed: () => _next(slides.length),
                child: Text(isLast ? l10n.actionGetStarted : l10n.actionNext),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One onboarding slide: an illustration, a title and a short text.
class _Slide extends StatelessWidget {
  const new({required this.icon, required this.title, required this.body});

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return SingleChildScrollView(
      padding: const EdgeInsetsDirectional.symmetric(horizontal: 32),
      child: Column(
        children: [
          const SizedBox(height: 24),
          SizedBox(
            width: 208,
            height: 208,
            child: Stack(
              children: [
                Container(
                  width: 192,
                  height: 192,
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: 96, color: scheme.onPrimaryContainer),
                ),
                // The amber dot echoes the oil-warning lamp of the brand.
                PositionedDirectional(
                  end: 0,
                  bottom: 8,
                  child: Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: scheme.tertiary,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.check, color: scheme.onTertiary),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 40),
          Text(
            title,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            body,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// The page indicator: the current page is a wider pill.
class _PageDots extends StatelessWidget {
  const new({required this.count, required this.current});

  final int count;
  final int current;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < count; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsetsDirectional.symmetric(horizontal: 4),
            width: i == current ? 24 : 8,
            height: 8,
            decoration: BoxDecoration(
              color: i == current ? scheme.primary : scheme.outlineVariant,
              borderRadius: BorderRadius.circular(999),
            ),
          ),
      ],
    );
  }
}
