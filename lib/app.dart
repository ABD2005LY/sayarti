import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sayarti/core/l10n/l10n.dart';
import 'package:sayarti/core/router/app_router.dart';
import 'package:sayarti/core/theme/app_theme.dart';
import 'package:sayarti/features/settings/domain/entities/app_settings.dart';
import 'package:sayarti/features/settings/presentation/providers/settings_controller.dart';

/// Root widget: theme, language and router.
///
/// Watching the settings here means a change of language or theme in
/// Profile rebuilds the whole app at once (SET-01).
class SayartiApp extends ConsumerWidget {
  /// Creates the root widget.
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    return MaterialApp.router(
      onGenerateTitle: (context) => context.l10n.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: switch (settings.themeMode) {
        AppThemeMode.system => ThemeMode.system,
        AppThemeMode.light => ThemeMode.light,
        AppThemeMode.dark => ThemeMode.dark,
      },
      locale: Locale(settings.language.code),
      supportedLocales: AppLocalizations.supportedLocales,
      // Material is a separate package since Flutter 3.50, so its own
      // delegates are used rather than the ones flutter_localizations lists.
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      routerConfig: ref.watch(routerProvider),
    );
  }
}
