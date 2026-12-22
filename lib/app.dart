import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'l10n/l10n_helper.dart';
import 'services/window_controls.dart';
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
  final GlobalKey<NavigatorState> _navKey = GlobalKey<NavigatorState>();
  late final KinoController _controller;
  late final bool _owned;
  late final AppLifecycleListener _lifecycle;
  bool _confirmingExit = false;

  @override
  void initState() {
    super.initState();
    _owned = widget.controller == null;
    _controller = widget.controller ?? KinoController();
    WindowControls.init();
    _lifecycle = AppLifecycleListener(onExitRequested: _handleExitRequested);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    if (_owned) _controller.dispose();
    super.dispose();
  }

  Future<AppExitResponse> _handleExitRequested() async {
    if (!_controller.running) {
      return AppExitResponse.exit;
    }
    if (_confirmingExit) {
      return AppExitResponse.cancel;
    }
    final ctx = _navKey.currentContext;
    if (ctx == null || !ctx.mounted) {
      _controller.stop();
      return AppExitResponse.exit;
    }
    _confirmingExit = true;
    try {
      final l = l10nOf(ctx);
      final confirmed = await showDialog<bool>(
        context: ctx,
        barrierDismissible: true,
        builder: (dialogCtx) => AlertDialog(
          title: Text(l.exitConfirmTitle, style: const TextStyle(fontSize: 15)),
          content: Text(
            l.exitConfirmBody,
            style: const TextStyle(fontSize: 13),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogCtx).pop(false),
              child: Text(l.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogCtx).pop(true),
              child: Text(l.exitConfirmAction),
            ),
          ],
        ),
      );
      if (confirmed == true) {
        _controller.stop();
        return AppExitResponse.exit;
      }
      return AppExitResponse.cancel;
    } finally {
      _confirmingExit = false;
    }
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
        final mode = _controller.themeModeNotifier.value;
        return MaterialApp(
          navigatorKey: _navKey,
          title: kAppName,
          debugShowCheckedModeBanner: false,
          themeMode: mode,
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
            final isDark = Theme.of(context).brightness == Brightness.dark;
            WindowControls.setDarkFrame(isDark);
            return child ?? const SizedBox.shrink();
          },
          home: WorkbenchScreen(controller: _controller),
        );
      },
    );
  }
}
