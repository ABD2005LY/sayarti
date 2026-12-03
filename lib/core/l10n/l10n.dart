import 'package:flutter/widgets.dart';
import 'package:sayarti/l10n/app_localizations.dart';

export 'package:sayarti/l10n/app_localizations.dart';

/// Short access to the generated translations: `context.l10n.appName`.
extension L10nContext on BuildContext {
  /// The translations for the current locale.
  AppLocalizations get l10n => AppLocalizations.of(this);
}
