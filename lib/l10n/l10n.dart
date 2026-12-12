import 'package:flutter/widgets.dart';

import 'app_localizations.dart';

/// `context.l10n.myQueueTitle` reads the current language's string.
extension AppLocalizationsX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}
