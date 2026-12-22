import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kinomux/app.dart';
import 'package:kinomux/models/app_locale.dart';
import 'package:kinomux/models/app_mode.dart';
import 'package:kinomux/state/kino_controller.dart';
import 'package:kinomux/ui/widgets/modern_color_picker.dart';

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

    await tester.tap(find.text('视频'));
    await tester.pumpAndSettle();
    expect(controller.mode, AppMode.video);

    await tester.tap(find.text('封装'));
    await tester.pumpAndSettle();
    expect(controller.mode, AppMode.mux);

    await tester.tap(find.text('拼接'));
    await tester.pumpAndSettle();
    expect(controller.mode, AppMode.concat);

    await tester.tap(find.text('命令预览'));
    await tester.pumpAndSettle();
    expect(controller.showCommandPreview, isTrue);

    await tester.tap(find.text('日志'));
    await tester.pumpAndSettle();
    expect(controller.showLog, isTrue);

    controller.setLocale(AppLocale.en);
    await tester.pumpAndSettle();
    expect(find.text('Audio'), findsWidgets);
    expect(find.text('Options'), findsOneWidget);
  });

  testWidgets(
      'Settings modal supports sub-page back/close navigation, MITNC license, Engines and ModernColorPicker',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final controller = KinoController(autoInit: false);
    addTearDown(controller.dispose);

    await tester.pumpWidget(KinoMuxApp(controller: controller));
    await tester.pumpAndSettle();

    // Open Settings modal from sidebar
    await tester.tap(find.text('设置'));
    await tester.pumpAndSettle();
    expect(find.textContaining('MITNC-1.0'), findsOneWidget);
    expect(find.byIcon(Icons.arrow_back), findsNothing);
    expect(find.byIcon(Icons.close), findsWidgets);

    // Navigate into Engines sub-page and verify zero layout errors
    await tester.tap(find.text('引擎'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.arrow_back), findsOneWidget);
    expect(find.text('重新检测'), findsOneWidget);

    // Go back to Settings main page
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.arrow_back), findsNothing);
    expect(find.textContaining('MITNC-1.0'), findsOneWidget);

    // Navigate into Appearance sub-page and verify ModernColorPicker + Reset button
    await tester.tap(find.text('外观').last);
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.arrow_back), findsOneWidget);
    expect(find.byType(ModernColorPicker), findsOneWidget);
    expect(find.text('恢复默认'), findsOneWidget);

    // Close whole modal via top-right close icon
    await tester.tap(find.byTooltip('关闭'));
    await tester.pumpAndSettle();
    expect(find.byType(ModernColorPicker), findsNothing);
  });

  testWidgets(
      'Sidebar shows unified single-row engine status while bottom bar stays task-focused',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final controller = KinoController(autoInit: false);
    addTearDown(controller.dispose);

    await tester.pumpWidget(KinoMuxApp(controller: controller));
    await tester.pumpAndSettle();

    // Missing FFmpeg -> sidebar shows missing, bottom bar shows Ready
    expect(find.text('未找到 FFmpeg'), findsOneWidget);
    expect(find.text('就绪'), findsOneWidget);

    // FFmpeg ready only -> sidebar shows FFmpeg (not '引擎就绪'), bottom bar has no ffmpeg version
    controller
      ..ffmpegReady = true
      ..ffmpegDir = '/opt/homebrew/bin'
      ..ffmpegStatus = 'ffmpeg version 7.1.1-essentials_build Copyright (c) 2000-2025'
      ..qaacReady = false;
    controller.notifyListeners();
    await tester.pumpAndSettle();

    expect(controller.ffmpegShortVersion, '7.1.1');
    expect(find.text('FFmpeg'), findsWidgets);
    expect(find.textContaining('ffmpeg version'), findsNothing);
    expect(find.text('就绪'), findsOneWidget);

    // Both FFmpeg & qaac ready -> single row shows 'FFmpeg · qaac'
    controller
      ..qaacReady = true
      ..qaacDir = r'C:\qaac'
      ..qaacStatus = 'qaac 2.85, CoreAudioToolbox 7.10.9.0';
    controller.notifyListeners();
    await tester.pumpAndSettle();

    expect(controller.qaacShortVersion, '2.85');
    expect(find.text('FFmpeg · qaac'), findsOneWidget);
  });

  testWidgets(
      'addFiles returns accurate DropImportResult and updates bottom queue count and log notifier',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final controller = KinoController(autoInit: false);
    addTearDown(controller.dispose);

    await tester.pumpWidget(KinoMuxApp(controller: controller));
    await tester.pumpAndSettle();

    final res = controller.addFiles([
      '/tmp/song_a.flac',
      '/tmp/song_b.wav',
      '/tmp/notes.txt',
      '/tmp/song_a.flac', // duplicate
    ]);
    expect(res.added, 2);
    expect(res.skipped, 2);
    expect(res.addedPaths, ['/tmp/song_a.flac', '/tmp/song_b.wav']);

    await tester.pumpAndSettle();
    expect(find.text('就绪 · 2 项'), findsOneWidget);

    // Throttled log notification updates StatusLogBar independently
    controller.addLog('hello from ffmpeg');
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('日志 (1)'), findsOneWidget);
  });
}
