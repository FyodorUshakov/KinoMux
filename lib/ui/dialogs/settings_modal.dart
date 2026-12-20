import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../../l10n/l10n_helper.dart';
import '../../models/app_locale.dart';
import '../../models/theme_settings.dart';
import '../../services/wallpaper_color.dart';
import '../../state/kino_controller.dart';
import '../../theme/kino_theme.dart';
import '../../version.dart';
import '../widgets/form_controls.dart';
import '../widgets/kino_logo.dart';
import '../widgets/modern_color_picker.dart';

enum SettingsPage { main, engines, appearance }

/// Unified settings sub-window with in-modal back navigation and top-right close.
class SettingsModal extends StatefulWidget {
  const SettingsModal({
    super.key,
    required this.controller,
    this.initialPage = SettingsPage.main,
  });

  final KinoController controller;
  final SettingsPage initialPage;

  static Future<void> show(
    BuildContext context, {
    required KinoController controller,
    SettingsPage initialPage = SettingsPage.main,
  }) {
    return showDialog<void>(
      context: context,
      builder: (_) => SettingsModal(
        controller: controller,
        initialPage: initialPage,
      ),
    );
  }

  @override
  State<SettingsModal> createState() => _SettingsModalState();
}

class _SettingsModalState extends State<SettingsModal> {
  late final List<SettingsPage> _stack;
  late final TextEditingController _ffCtrl;
  late final TextEditingController _qaacCtrl;
  String _wallpaperMsg = '';

  SettingsPage get _current => _stack.last;
  bool get _canGoBack => _stack.length > 1;

  @override
  void initState() {
    super.initState();
    _stack = [widget.initialPage];
    _ffCtrl = TextEditingController(text: widget.controller.userFfmpegDir);
    _qaacCtrl = TextEditingController(text: widget.controller.userQaacDir);
  }

  @override
  void dispose() {
    _ffCtrl.dispose();
    _qaacCtrl.dispose();
    super.dispose();
  }

  void _push(SettingsPage page) {
    setState(() {
      _wallpaperMsg = '';
      if (page == SettingsPage.engines) {
        _ffCtrl.text = widget.controller.userFfmpegDir;
        _qaacCtrl.text = widget.controller.userQaacDir;
      }
      _stack.add(page);
    });
  }

  void _pop() {
    if (_canGoBack) {
      setState(() => _stack.removeLast());
    } else {
      Navigator.pop(context);
    }
  }

  Future<void> _pickDir(TextEditingController ctrl) async {
    final dir = await FilePicker.platform.getDirectoryPath();
    if (dir != null && dir.isNotEmpty) {
      setState(() => ctrl.text = dir);
    }
  }

  Future<void> _saveEngines() async {
    final c = widget.controller;
    c.updateCommon(() {
      c.userFfmpegDir = _ffCtrl.text.trim();
      c.userQaacDir = _qaacCtrl.text.trim();
    });
    await c.refreshEngines(forceHwProbe: true);
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final t = kinoTokensOf(context);
    final l = l10nOf(context);

    return ListenableBuilder(
      listenable: c,
      builder: (context, _) {
        final title = switch (_current) {
          SettingsPage.main => l.settings,
          SettingsPage.engines => l.engines,
          SettingsPage.appearance => l.appearance,
        };
        const width = 460.0;

        return Dialog(
          backgroundColor: t.panelBg,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: BorderSide(color: t.hairlineStrong),
          ),
          clipBehavior: Clip.antiAlias,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 140),
            curve: Curves.easeOut,
            width: width,
            constraints: const BoxConstraints(maxHeight: 620),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Unified sub-window header: optional Back (←), Title, Close (×)
                Container(
                  height: 44,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: t.sidebarBg,
                    border: Border(bottom: BorderSide(color: t.hairline)),
                  ),
                  child: Row(
                    children: [
                      if (_canGoBack)
                        Tooltip(
                          message: l.back,
                          child: InkWell(
                            onTap: _pop,
                            borderRadius: BorderRadius.circular(5),
                            hoverColor: t.hoverBg,
                            child: Padding(
                              padding: const EdgeInsets.all(6),
                              child: Icon(
                                Icons.arrow_back,
                                size: 16,
                                color: t.textMuted,
                              ),
                            ),
                          ),
                        )
                      else
                        const SizedBox(width: 6),
                      const SizedBox(width: 4),
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w500,
                          color: t.textPrimary,
                        ),
                      ),
                      const Spacer(),
                      Tooltip(
                        message: l.close,
                        child: InkWell(
                          onTap: () => Navigator.pop(context),
                          borderRadius: BorderRadius.circular(5),
                          hoverColor: t.hoverBg,
                          child: Padding(
                            padding: const EdgeInsets.all(6),
                            child: Icon(
                              Icons.close,
                              size: 16,
                              color: t.textMuted,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Scrollable body
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: switch (_current) {
                      SettingsPage.main => _buildMainPage(context),
                      SettingsPage.engines => _buildEnginesPage(context),
                      SettingsPage.appearance => _buildAppearancePage(context),
                    },
                  ),
                ),

                // Sub-page footer where needed
                if (_current == SettingsPage.engines)
                  _buildEnginesFooter(context)
                else if (_current == SettingsPage.appearance)
                  _buildAppearanceFooter(context),
              ],
            ),
          ),
        );
      },
    );
  }

  // ------------------------------------------------------------- Main Page

  Widget _buildMainPage(BuildContext context) {
    final c = widget.controller;
    final t = kinoTokensOf(context);
    final l = l10nOf(context);
    final primary = Theme.of(context).colorScheme.primary;
    final modeLabel = switch (c.theme.mode) {
      AppThemeMode.system => l.themeSystem,
      AppThemeMode.light => l.themeLight,
      AppThemeMode.dark => l.themeDark,
    };
    final hex =
        '#${c.theme.seed.toARGB32().toRadixString(16).padLeft(8, '0').substring(2).toUpperCase()}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        FieldLabel(l.language),
        CompactDropdown<AppLocale>(
          value: c.locale,
          items: [
            for (final loc in AppLocale.values)
              DropdownMenuItem(value: loc, child: Text(loc.label)),
          ],
          onChanged: (v) {
            if (v != null) c.setLocale(v);
          },
        ),
        const SizedBox(height: 14),
        _NavRowTile(
          icon: Icons.memory_outlined,
          title: l.engines,
          subtitle: c.ffmpegReady
              ? (c.qaacReady ? 'FFmpeg · qaac' : 'FFmpeg')
              : l.engineMissing,
          onTap: () => _push(SettingsPage.engines),
        ),
        const SizedBox(height: 6),
        _NavRowTile(
          icon: Icons.palette_outlined,
          title: l.appearance,
          subtitle: '$modeLabel · $hex',
          onTap: () => _push(SettingsPage.appearance),
        ),
        const SizedBox(height: 16),
        Divider(color: t.hairline),
        const SizedBox(height: 14),

        // About block with synchronized geometric logo
        Row(
          children: [
            KinoLogoMark(size: 32, accentColor: primary),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$kAppName $kAppVersion',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w500,
                      color: t.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    l.copyrightLine,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 11.5, color: t.textMuted),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        SelectableText(
          kRepoUrl,
          style: TextStyle(
            fontFamily: kMonoFont,
            fontSize: 11,
            color: t.textFaint,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          l.licenseNote,
          style: TextStyle(
            fontSize: 11.5,
            color: t.textMuted,
            height: 1.45,
          ),
        ),
      ],
    );
  }

  // ------------------------------------------------------------- Engines Page

  Widget _buildEnginesPage(BuildContext context) {
    final c = widget.controller;
    final l = l10nOf(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _EngineCard(
          title: l.ffmpegEngine,
          ready: c.ffmpegReady,
          detecting: c.engineDetecting,
          statusText: c.ffmpegStatus,
          detectedDir: c.ffmpegDir,
          extraInfo: c.hwEncoders.isNotEmpty
              ? 'GPU: ${(c.hwEncoders.toList()..sort()).join(', ')}'
              : null,
          controller: _ffCtrl,
          onBrowse: () => _pickDir(_ffCtrl),
          onReset: () {
            setState(() => _ffCtrl.clear());
            c.resetFfmpegDir();
          },
        ),
        if (Platform.isWindows) ...[
          const SizedBox(height: 12),
          _EngineCard(
            title: l.qaacEngine,
            ready: c.qaacReady,
            detecting: c.engineDetecting,
            statusText: c.qaacStatus,
            detectedDir: c.qaacDir,
            controller: _qaacCtrl,
            onBrowse: () => _pickDir(_qaacCtrl),
            onReset: () {
              setState(() => _qaacCtrl.clear());
              c.resetQaacDir();
            },
          ),
        ],
      ],
    );
  }

  Widget _buildEnginesFooter(BuildContext context) {
    final c = widget.controller;
    final t = kinoTokensOf(context);
    final l = l10nOf(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: t.sidebarBg,
        border: Border(top: BorderSide(color: t.hairline)),
      ),
      child: Row(
        children: [
          ToolbarButton(
            label: l.recheck,
            icon: Icons.refresh,
            onPressed: c.engineDetecting
                ? null
                : () => c.refreshEngines(forceHwProbe: true),
          ),
          const Spacer(),
          FilledButton(
            style: FilledButton.styleFrom(
              minimumSize: const Size(76, 30),
              padding: const EdgeInsets.symmetric(horizontal: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
              ),
            ),
            onPressed: c.engineDetecting
                ? null
                : () async {
                    await _saveEngines();
                    if (context.mounted) _pop();
                  },
            child: Text(l.save, style: const TextStyle(fontSize: 12.5)),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------- Appearance Page

  Widget _buildAppearancePage(BuildContext context) {
    final c = widget.controller;
    final t = kinoTokensOf(context);
    final l = l10nOf(context);
    final theme = c.theme;

    return Column(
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
        const SizedBox(height: 14),

        FieldLabel(l.accentColor),
        Wrap(
          spacing: 7,
          runSpacing: 7,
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
        const SizedBox(height: 12),

        Row(
          children: [
            ToolbarButton(
              label: c.wallpaperExtracting ? l.extracting : l.fromWallpaper,
              icon: Icons.wallpaper_outlined,
              onPressed: !WallpaperColor.supported || c.wallpaperExtracting
                  ? null
                  : () async {
                      final ok = await c.applyWallpaperTheme();
                      if (mounted) {
                        setState(() {
                          _wallpaperMsg = ok ? '' : l.wallpaperFailed;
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
                  style: TextStyle(fontSize: 11.5, color: t.statusWarn),
                ),
              ),
          ],
        ),
        const SizedBox(height: 16),

        FieldLabel(l.customColor),
        ModernColorPicker(
          color: theme.seed,
          onChanged: c.setCustomTheme,
        ),
      ],
    );
  }

  Widget _buildAppearanceFooter(BuildContext context) {
    final c = widget.controller;
    final t = kinoTokensOf(context);
    final l = l10nOf(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: t.sidebarBg,
        border: Border(top: BorderSide(color: t.hairline)),
      ),
      child: Row(
        children: [
          ToolbarButton(
            label: l.restoreDefault,
            onPressed: () {
              c.setPresetTheme(0);
              c.setThemeMode(AppThemeMode.system);
            },
          ),
          const Spacer(),
        ],
      ),
    );
  }
}

class _NavRowTile extends StatelessWidget {
  const _NavRowTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = kinoTokensOf(context);
    return Material(
      color: t.subtleBg,
      borderRadius: BorderRadius.circular(7),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(7),
        hoverColor: t.hoverBg,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(7),
            border: Border.all(color: t.hairline),
          ),
          child: Row(
            children: [
              Icon(icon, size: 17, color: t.textMuted),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(fontSize: 12.5, color: t.textPrimary),
                    ),
                    Text(
                      subtitle,
                      style: TextStyle(fontSize: 11.5, color: t.textFaint),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, size: 16, color: t.textFaint),
            ],
          ),
        ),
      ),
    );
  }
}

class _EngineCard extends StatelessWidget {
  const _EngineCard({
    required this.title,
    required this.ready,
    required this.detecting,
    required this.statusText,
    required this.detectedDir,
    required this.controller,
    required this.onBrowse,
    required this.onReset,
    this.extraInfo,
  });

  final String title;
  final bool ready;
  final bool detecting;
  final String statusText;
  final String detectedDir;
  final String? extraInfo;
  final TextEditingController controller;
  final VoidCallback onBrowse;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final t = kinoTokensOf(context);
    final l = l10nOf(context);
    final dotColor =
        detecting ? t.statusWarn : (ready ? t.statusOk : t.statusErr);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: t.subtleBg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: t.hairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: dotColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: t.textPrimary,
                ),
              ),
              const Spacer(),
              Text(
                detecting
                    ? l.detecting
                    : (ready ? l.available : l.unavailable),
                style: TextStyle(fontSize: 12, color: dotColor),
              ),
            ],
          ),
          if (statusText.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              statusText,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: kMonoFont,
                fontSize: 11,
                color: t.textMuted,
              ),
            ),
          ],
          if (detectedDir.isNotEmpty) ...[
            const SizedBox(height: 3),
            Text(
              detectedDir,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 11, color: t.textFaint),
            ),
          ],
          if (extraInfo != null) ...[
            const SizedBox(height: 4),
            Text(
              extraInfo!,
              style: TextStyle(
                fontFamily: kMonoFont,
                fontSize: 11,
                color: t.statusOk,
              ),
            ),
          ],
          const SizedBox(height: 10),
          FieldLabel(l.manualDir),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  style: const TextStyle(fontSize: 12),
                  decoration: InputDecoration(hintText: l.manualDirHint),
                ),
              ),
              const SizedBox(width: 6),
              ToolbarButton(label: l.browse, onPressed: onBrowse),
              if (controller.text.isNotEmpty) ...[
                const SizedBox(width: 6),
                ToolbarButton(label: l.restoreAuto, onPressed: onReset),
              ],
            ],
          ),
        ],
      ),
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
        width: 24,
        height: 24,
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
