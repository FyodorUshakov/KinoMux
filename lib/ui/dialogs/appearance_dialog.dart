import 'package:flex_color_picker/flex_color_picker.dart';
import 'package:flutter/material.dart';

import '../../l10n/l10n_helper.dart';
import '../../models/theme_settings.dart';
import '../../services/wallpaper_color.dart';
import '../../state/kino_controller.dart';
import '../../theme/kino_theme.dart';
import '../widgets/form_controls.dart';

class AppearanceDialog extends StatefulWidget {
  const AppearanceDialog({super.key, required this.controller});

  final KinoController controller;

  @override
  State<AppearanceDialog> createState() => _AppearanceDialogState();
}

class _AppearanceDialogState extends State<AppearanceDialog> {
  String _wallpaperMsg = '';

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final t = kinoTokensOf(context);
    final l = l10nOf(context);

    return ListenableBuilder(
      listenable: c,
      builder: (context, _) {
        final theme = c.theme;
        return AlertDialog(
          title: Text(l.appearance, style: const TextStyle(fontSize: 15)),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  FieldLabel(l.themeMode),
                  PillSelector<AppThemeMode>(
                    options: [
                      (AppThemeMode.system, l.themeSystem),
                      (AppThemeMode.light, l.themeLight),
                      (AppThemeMode.dark, l.themeDark),
                    ],
                    selected: theme.mode,
                    onChanged: c.setThemeMode,
                  ),
                  const SizedBox(height: 16),

                  FieldLabel(l.accentColor),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (var i = 0; i < ThemeSettings.presets.length; i++)
                        _ColorSwatch(
                          color: ThemeSettings.presets[i],
                          selected: theme.source == ThemeSource.preset &&
                              theme.presetIndex == i,
                          onTap: () => c.setPresetTheme(i),
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Wallpaper color (Windows)
                  Row(
                    children: [
                      ToolbarButton(
                        label: c.wallpaperExtracting
                            ? l.extracting
                            : l.fromWallpaper,
                        icon: Icons.wallpaper_outlined,
                        onPressed:
                            !WallpaperColor.supported || c.wallpaperExtracting
                                ? null
                                : () async {
                                    final ok = await c.applyWallpaperTheme();
                                    if (mounted) {
                                      setState(() {
                                        _wallpaperMsg =
                                            ok ? '' : l.wallpaperFailed;
                                      });
                                    }
                                  },
                      ),
                      const SizedBox(width: 8),
                      if (!WallpaperColor.supported)
                        Expanded(
                          child: Text(
                            l.wallpaperOnlyWindows,
                            style: TextStyle(fontSize: 11.5, color: t.textFaint),
                          ),
                        )
                      else if (_wallpaperMsg.isNotEmpty)
                        Expanded(
                          child: Text(
                            _wallpaperMsg,
                            style: TextStyle(
                              fontSize: 11.5,
                              color: t.statusWarn,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  FieldLabel(l.customColor),
                  ColorPicker(
                    color: theme.seed,
                    onColorChanged: c.setCustomTheme,
                    width: 28,
                    height: 28,
                    borderRadius: 6,
                    spacing: 6,
                    runSpacing: 6,
                    wheelDiameter: 150,
                    enableShadesSelection: false,
                    showColorCode: true,
                    colorCodeHasColor: false,
                    pickersEnabled: const <ColorPickerType, bool>{
                      ColorPickerType.wheel: true,
                      ColorPickerType.primary: false,
                      ColorPickerType.accent: false,
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                c.setPresetTheme(0);
                c.setThemeMode(AppThemeMode.system);
              },
              child: Text(l.restoreAuto),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l.close),
            ),
          ],
        );
      },
    );
  }
}

class _ColorSwatch extends StatelessWidget {
  const _ColorSwatch({
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = kinoTokensOf(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        width: 26,
        height: 26,
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: selected ? t.textPrimary : Colors.transparent,
            width: 1.8,
          ),
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
      ),
    );
  }
}
