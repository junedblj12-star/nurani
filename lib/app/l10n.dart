import 'package:flutter/widgets.dart';
import 'package:nurani/l10n/app_localizations.dart';

export 'package:nurani/l10n/app_localizations.dart';

extension AppLocalizationsX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}
