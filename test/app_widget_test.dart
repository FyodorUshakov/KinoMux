import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kinomux/app.dart';
import 'package:kinomux/models/app_locale.dart';
import 'package:kinomux/models/app_mode.dart';
import 'package:kinomux/state/kino_controller.dart';

void main() {
  testWidgets('KinoMux workbench switches modes, toggles panels, and changes locale',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final controller = KinoController(autoInit: false);
    addTearDown(controller.dispose);

    await tester.pumpWidget(KinoMuxApp(controller: controller));
    await tester.pumpAndSettle();

    expect(find.text('KinoMux'), findsOneWidget);
    expect(find.text('音频'), findsWidgets);
    expect(find.text('视频'), findsOneWidget);
    expect(find.text('封装'), findsOneWidget);
    expect(find.text('拼接'), findsOneWidget);

    // Switch to Video mode
    await tester.tap(find.text('视频'));
    await tester.pumpAndSettle();
    expect(controller.mode, AppMode.video);

    // Switch to Mux mode
    await tester.tap(find.text('封装'));
    await tester.pumpAndSettle();
    expect(controller.mode, AppMode.mux);

    // Switch to Concat mode
    await tester.tap(find.text('拼接'));
    await tester.pumpAndSettle();
    expect(controller.mode, AppMode.concat);

    // Toggle command preview & log drawer
    await tester.tap(find.text('命令预览'));
    await tester.pumpAndSettle();
    expect(controller.showCommandPreview, isTrue);

    await tester.tap(find.text('日志'));
    await tester.pumpAndSettle();
    expect(controller.showLog, isTrue);

    // Switch locale to English
    controller.setLocale(AppLocale.en);
    await tester.pumpAndSettle();
    expect(find.text('Audio'), findsWidgets);
    expect(find.text('Options'), findsOneWidget);
  });
}
