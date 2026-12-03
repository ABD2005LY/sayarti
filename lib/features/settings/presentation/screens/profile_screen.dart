import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sayarti/core/format/app_format.dart';
import 'package:sayarti/core/l10n/l10n.dart';
import 'package:sayarti/core/theme/status_colors.dart';
import 'package:sayarti/core/widgets/failure_text.dart';
import 'package:sayarti/core/widgets/state_views.dart';
import 'package:sayarti/features/auth/domain/entities/app_user.dart';
import 'package:sayarti/features/auth/presentation/providers/session_controller.dart';
import 'package:sayarti/features/settings/domain/entities/app_settings.dart';
import 'package:sayarti/features/settings/presentation/providers/settings_controller.dart';
import 'package:sayarti/features/settings/presentation/widgets/profile_header.dart';

/// Profile and settings: language, theme, reminders, privacy (SET-01,
/// SET-02).
///
/// The owner sees it as a tab; a workshop opens it from its home screen, so
/// the reminder settings, which only owners use, are hidden there.
class ProfileScreen extends ConsumerWidget {
  /// Creates the screen.
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final user = ref.watch(sessionProvider);
    final settings = ref.watch(settingsProvider);
    final isOwner = user?.role != UserRole.workshop;
    final deleting = ref.watch(accountControllerProvider).isLoading;
    final critical = context.statusColors.critical;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.profileTitle)),
      body: ListView(
        padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 24),
        children: [
          if (user != null) ProfileHeader(user: user),
          SectionHeader(l10n.profilePrefs),
          Card(
            child: Padding(
              padding: const EdgeInsetsDirectional.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(l10n.profileLanguage, style: theme.textTheme.titleSmall),
                  const SizedBox(height: 8),
                  SegmentedButton<AppLanguage>(
                    showSelectedIcon: false,
                    segments: [
                      ButtonSegment(
                        value: AppLanguage.arabic,
                        label: Text(l10n.languageArabic),
                      ),
                      ButtonSegment(
                        value: AppLanguage.english,
                        label: Text(l10n.languageEnglish),
                      ),
                    ],
                    selected: {settings.language},
                    onSelectionChanged: (selection) => _change(
                      context,
                      ref,
                      (s) => s.copyWith(language: selection.first),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(l10n.profileTheme, style: theme.textTheme.titleSmall),
                  const SizedBox(height: 8),
                  SegmentedButton<AppThemeMode>(
                    showSelectedIcon: false,
                    segments: [
                      ButtonSegment(
                        value: AppThemeMode.system,
                        label: Text(l10n.themeSystem),
                        icon: const Icon(Icons.brightness_auto_outlined),
                      ),
                      ButtonSegment(
                        value: AppThemeMode.light,
                        label: Text(l10n.themeLight),
                        icon: const Icon(Icons.light_mode_outlined),
                      ),
                      ButtonSegment(
                        value: AppThemeMode.dark,
                        label: Text(l10n.themeDark),
                        icon: const Icon(Icons.dark_mode_outlined),
                      ),
                    ],
                    selected: {settings.themeMode},
                    onSelectionChanged: (selection) => _change(
                      context,
                      ref,
                      (s) => s.copyWith(themeMode: selection.first),
                    ),
                  ),
                  if (isOwner) ...[
                    const SizedBox(height: 16),
                    Text(l10n.profileLead, style: theme.textTheme.titleSmall),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: [
                        for (final days in AppSettings.leadDayOptions)
                          ChoiceChip(
                            label: Text(
                              l10n.profileLeadDays(context.fmt.number(days)),
                            ),
                            selected: settings.leadDays == days,
                            onSelected: (_) => _change(
                              context,
                              ref,
                              (s) => s.copyWith(leadDays: days),
                            ),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
          if (isOwner) ...[
            SectionHeader(l10n.profileNotifications),
            Card(
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  SwitchListTile(
                    secondary: const Icon(Icons.build_outlined),
                    title: Text(l10n.notifyService),
                    value: settings.notifyService,
                    onChanged: (on) => _change(
                      context,
                      ref,
                      (s) => s.copyWith(notifyService: on),
                    ),
                  ),
                  SwitchListTile(
                    secondary: const Icon(Icons.shield_outlined),
                    title: Text(l10n.notifyInsurance),
                    value: settings.notifyInsurance,
                    onChanged: (on) => _change(
                      context,
                      ref,
                      (s) => s.copyWith(notifyInsurance: on),
                    ),
                  ),
                  SwitchListTile(
                    secondary: const Icon(Icons.description_outlined),
                    title: Text(l10n.notifyRegistration),
                    value: settings.notifyRegistration,
                    onChanged: (on) => _change(
                      context,
                      ref,
                      (s) => s.copyWith(notifyRegistration: on),
                    ),
                  ),
                  SwitchListTile(
                    secondary: const Icon(Icons.speed_outlined),
                    title: Text(l10n.notifyOdometer),
                    value: settings.notifyOdometer,
                    onChanged: (on) => _change(
                      context,
                      ref,
                      (s) => s.copyWith(notifyOdometer: on),
                    ),
                  ),
                ],
              ),
            ),
          ],
          SectionHeader(l10n.profilePrivacy),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.download_outlined),
                  title: Text(l10n.profileExport),
                  onTap: () => _showExport(context),
                ),
                const Divider(height: 1),
                ListTile(
                  enabled: !deleting,
                  leading: Icon(Icons.delete_outline, color: critical),
                  title: Text(
                    l10n.profileDelete,
                    style: TextStyle(color: critical),
                  ),
                  trailing: deleting
                      ? const SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : null,
                  onTap: () => unawaited(_confirmDelete(context, ref)),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.logout),
                  title: Text(l10n.profileSignOut),
                  onTap: () =>
                      unawaited(ref.read(sessionProvider.notifier).signOut()),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(
            l10n.demoNotice,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  void _change(
    BuildContext context,
    WidgetRef ref,
    AppSettings Function(AppSettings current) change,
  ) {
    unawaited(
      ref.read(settingsProvider.notifier).change(change).then((_) {
        // The language may just have changed, so the message is read from
        // the context after the rebuild, in the new language.
        if (context.mounted) showMessage(context, context.l10n.profileSaved);
      }),
    );
  }

  void _showExport(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => Consumer(
        // Watched rather than read: the services may still be loading
        // when the dialog opens.
        builder: (context, ref, _) => AlertDialog(
          title: Text(context.l10n.profileExportTitle),
          content: SizedBox(
            width: double.maxFinite,
            child: SingleChildScrollView(
              child: SelectableText(
                ref.watch(exportDataProvider),
                // JSON reads left to right in either language.
                textDirection: TextDirection.ltr,
                style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(context.l10n.actionClose),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final fmt = context.fmt;
    final critical = context.statusColors.critical;
    final onCritical = Theme.of(context).colorScheme.onError;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.profileDelete),
        content: Text(l10n.profileDeleteQuestion),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.actionCancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: critical,
              foregroundColor: onCritical,
              // The theme makes filled buttons full width; in a dialog's
              // action row that would have no width to fill.
              minimumSize: const Size(64, 48),
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.actionDelete),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    // Captured now: after a successful delete the router leaves this screen.
    final messenger = ScaffoldMessenger.of(context);
    final failure = await ref
        .read(accountControllerProvider.notifier)
        .deleteAccount();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            failure == null ? l10n.profileDeleted : failure.message(l10n, fmt),
          ),
        ),
      );
  }
}
