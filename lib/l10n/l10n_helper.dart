import 'package:flutter/widgets.dart';

import 'app_localizations.dart';

export 'app_localizations.dart';

AppLocalizations? gL10n;

AppLocalizations l10nOf(BuildContext context) =>
    Localizations.of<AppLocalizations>(context, AppLocalizations)!;

String l10n(String Function(AppLocalizations) pick, String fallback) =>
    gL10n == null ? fallback : pick(gL10n!);
