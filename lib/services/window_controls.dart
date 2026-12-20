import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Bridges custom frameless titlebar actions to native Win32 runner.
class WindowControls {
  static const _channel = MethodChannel('kinomux/window');

  static final ValueNotifier<bool> isMaximized = ValueNotifier<bool>(false);
  static bool _initialized = false;

  static bool get usesCustomWindowButtons => Platform.isWindows;
  static bool get hasMacTrafficLights => Platform.isMacOS;

  static void init() {
    if (_initialized || !Platform.isWindows) return;
    _initialized = true;
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'onMaximizeChanged' && call.arguments is bool) {
        isMaximized.value = call.arguments as bool;
      }
    });
    _channel.invokeMethod<bool>('isMaximized').then((v) {
      if (v != null) isMaximized.value = v;
    }).catchError((_) {});
  }

  static Future<void> startDrag() async {
    if (!Platform.isWindows) return;
    try {
      await _channel.invokeMethod<void>('startDrag');
    } catch (_) {}
  }

  static Future<void> minimize() async {
    if (!Platform.isWindows) return;
    try {
      await _channel.invokeMethod<void>('minimize');
    } catch (_) {}
  }

  static Future<void> toggleMaximize() async {
    if (!Platform.isWindows) return;
    try {
      final v = await _channel.invokeMethod<bool>('toggleMaximize');
      if (v != null) isMaximized.value = v;
    } catch (_) {}
  }

  static Future<void> close() async {
    if (!Platform.isWindows) return;
    try {
      await _channel.invokeMethod<void>('close');
    } catch (_) {}
  }

  static Future<void> setDarkFrame(bool dark) async {
    if (!Platform.isWindows) return;
    try {
      await _channel.invokeMethod<void>('setDarkFrame', dark);
    } catch (_) {}
  }
}
