import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'l10n/l10n_helper.dart';
import 'state/kino_controller.dart';
import 'theme/kino_theme.dart';
import 'ui/workbench_screen.dart';
import 'version.dart';

class KinoMuxApp extends StatefulWidget {
  const KinoMuxApp({super.key, this.controller});

  final KinoController? controller;

  @override
  State<KinoMuxApp> createState() => _KinoMuxAppState();
}

class _KinoMuxAppState extends State<KinoMuxApp> {
  late final KinoController _controller;
  late final bool _owned;

  @override
  void initState() {
    super.initState();
    _owned = widget.controller == null;
    _controller = widget.controller ?? KinoController();
  }

  @override
  void dispose() {
    if (_owned) _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        _controller.themeSeed,
        _controller.themeModeNotifier,
        _controller.localeNotifier,
      ]),
      builder: (context, _) {
        final seed = _controller.themeSeed.value;
        return MaterialApp(
          title: kAppName,
          debugShowCheckedModeBanner: false,
          themeMode: _controller.themeModeNotifier.value,
          theme: buildKinoTheme(seed, Brightness.light),
          darkTheme: buildKinoTheme(seed, Brightness.dark),
          locale: _controller.localeNotifier.value,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          builder: (context, child) {
            gL10n = AppLocalizations.of(context);
            return child ?? const SizedBox.shrink();
          },
          home: WorkbenchScreen(controller: _controller),
        );
      },
    );
  }
}
