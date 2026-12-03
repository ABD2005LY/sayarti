import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sayarti/core/format/app_format.dart';
import 'package:sayarti/core/l10n/l10n.dart';
import 'package:sayarti/core/widgets/failure_text.dart';
import 'package:sayarti/core/widgets/state_views.dart';
import 'package:sayarti/features/auth/domain/entities/app_user.dart';
import 'package:sayarti/features/auth/presentation/providers/session_controller.dart';

/// A new user chooses to use the app as a car owner or as a workshop
/// (AUTH-04).
///
/// The role is saved once; the router then opens the matching home screen by
/// itself.
class RoleScreen extends ConsumerStatefulWidget {
  /// Creates the screen.
  const new({super.key});

  @override
  ConsumerState<RoleScreen> createState() => _RoleScreenState();
}

class _RoleScreenState extends ConsumerState<RoleScreen> {
  UserRole? _busy;

  Future<void> _choose(UserRole role) async {
    setState(() => _busy = role);
    final failure = await ref.read(sessionProvider.notifier).chooseRole(role);
    if (!mounted) return;
    setState(() => _busy = null);
    if (failure != null) {
      showMessage(context, failure.message(context.l10n, context.fmt));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        actions: [
          // A user who signed up by mistake can leave before choosing.
          IconButton(
            tooltip: l10n.profileSignOut,
            icon: const Icon(Icons.logout),
            onPressed: _busy == null
                ? () => ref.read(sessionProvider.notifier).signOut()
                : null,
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsetsDirectional.fromSTEB(24, 8, 24, 24),
          children: [
            Text(
              l10n.roleTitle,
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 24),
            _RoleCard(
              icon: Icons.directions_car,
              title: l10n.roleOwnerTitle,
              body: l10n.roleOwnerBody,
              busy: _busy == UserRole.owner,
              onTap: _busy == null ? () => _choose(UserRole.owner) : null,
            ),
            const SizedBox(height: 16),
            _RoleCard(
              icon: Icons.build,
              title: l10n.roleWorkshopTitle,
              body: l10n.roleWorkshopBody,
              busy: _busy == UserRole.workshop,
              onTap: _busy == null ? () => _choose(UserRole.workshop) : null,
            ),
            const SizedBox(height: 24),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.verified_user_outlined,
                  size: 20,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.roleNote,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// A large tappable card for one role.
class _RoleCard extends StatelessWidget {
  const new({
    required this.icon,
    required this.title,
    required this.body,
    required this.busy,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String body;
  final bool busy;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsetsDirectional.all(20),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icon, size: 30, color: scheme.onPrimaryContainer),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      body,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (busy)
                const SizedBox.square(
                  dimension: 24,
                  child: CircularProgressIndicator(strokeWidth: 2.5),
                )
              else
                Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}
