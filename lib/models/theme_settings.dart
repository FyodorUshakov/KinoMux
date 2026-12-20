import 'dart:convert';

import 'package:flutter/material.dart';

enum ThemeSource { preset, custom, wallpaper }

enum AppThemeMode { system, light, dark }

extension AppThemeModeX on AppThemeMode {
  ThemeMode get materialMode => switch (this) {
        AppThemeMode.system => ThemeMode.system,
        AppThemeMode.light => ThemeMode.light,
        AppThemeMode.dark => ThemeMode.dark,
      };
}

class ThemeSettings {
  ThemeSource source;
  AppThemeMode mode;
  int presetIndex;
  Color customColor;
  Color? wallpaperColor;

  ThemeSettings({
    this.source = ThemeSource.preset,
    this.mode = AppThemeMode.system,
    this.presetIndex = 0,
    this.customColor = defaultPreset,
    this.wallpaperColor,
  });

  static const defaultPreset = Color(0xFF4C9AFF);

  static const presets = <Color>[
    Color(0xFF4C9AFF), // Sky Blue (default)
    Color(0xFF3B82F6), // Blue
    Color(0xFF0EA5E9), // Cyan
    Color(0xFF14B8A6), // Teal
    Color(0xFF22C55E), // Green
    Color(0xFF84CC16), // Lime
    Color(0xFFEAB308), // Amber
    Color(0xFFF97316), // Orange
    Color(0xFFEF4444), // Coral
    Color(0xFFEC4899), // Pink
    Color(0xFFA855F7), // Purple
    Color(0xFF6366F1), // Indigo
    Color(0xFF64748B), // Slate
  ];

  Color get seed => switch (source) {
        ThemeSource.preset =>
          presets[presetIndex.clamp(0, presets.length - 1)],
        ThemeSource.custom => customColor,
        ThemeSource.wallpaper =>
          wallpaperColor ?? presets[presetIndex.clamp(0, presets.length - 1)],
      };

  factory ThemeSettings.fromJson(Map<String, dynamic> json) {
    return ThemeSettings(
      source: ThemeSource.values.asNameMap()[json['source']] ??
          ThemeSource.preset,
      mode: AppThemeMode.values.asNameMap()[json['mode']] ??
          AppThemeMode.system,
      presetIndex: (json['presetIndex'] as num?)?.toInt() ?? 0,
      customColor: _colorFromInt((json['customColor'] as num?)?.toInt()) ??
          defaultPreset,
      wallpaperColor: _colorFromInt((json['wallpaperColor'] as num?)?.toInt()),
    );
  }

  Map<String, dynamic> toJson() => {
        'source': source.name,
        'mode': mode.name,
        'presetIndex': presetIndex,
        'customColor': customColor.toARGB32(),
        'wallpaperColor': wallpaperColor?.toARGB32(),
      };

  String encode() => jsonEncode(toJson());

  static ThemeSettings decode(String raw) {
    try {
      return ThemeSettings.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return ThemeSettings();
    }
  }

  static Color? _colorFromInt(int? v) =>
      v == null ? null : Color(v & 0xFFFFFFFF);
}
