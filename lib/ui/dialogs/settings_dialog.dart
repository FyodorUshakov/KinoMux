import 'package:flutter/material.dart';

import '../../l10n/l10n_helper.dart';
import '../../models/app_locale.dart';
import '../../state/kino_controller.dart';
import '../../theme/kino_theme.dart';
import '../../version.dart';
import '../widgets/form_controls.dart';
import 'appearance_dialog.dart';
import 'engines_dialog.dart';

class SettingsDialog extends StatelessWidget {
  const SettingsDialog({super.key, required this.controller});

  final KinoController controller;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final t = kinoTokensOf(context);
    final l = l10nOf(context);

    return ListenableBuilder(
      listenable: c,
      builder: (context, _) {
        return AlertDialog(
          title: Text(l.settings, style: const TextStyle(fontSize: 15)),
          content: SizedBox(
            width: 400,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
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
                _SettingsTile(
                  icon: Icons.memory_outlined,
                  title: l.engines,
                  subtitle: c.ffmpegReady
                      ? (c.qaacReady ? 'FFmpeg · qaac' : 'FFmpeg')
                      : l.engineMissing,
                  onTap: () {
                    Navigator.pop(context);
                    showDialog<void>(
                      context: context,
                      builder: (_) => EnginesDialog(controller: c),
                    );
                  },
                ),
                const SizedBox(height: 6),
                _SettingsTile(
                  icon: Icons.palette_outlined,
                  title: l.appearance,
                  subtitle: switch (c.theme.mode) {
                    _ => '${c.theme.mode.name} · #${c.theme.seed.toARGB32().toRadixString(16).substring(2).toUpperCase()}',
                  },
                  onTap: () {
                    Navigator.pop(context);
                    showDialog<void>(
                      context: context,
                      builder: (_) => AppearanceDialog(controller: c),
                    );
                  },
                ),
                const SizedBox(height: 14),
                Divider(color: t.hairline),
                const SizedBox(height: 10),
                Text(
                  '$kAppName $kAppVersion',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: t.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l.copyrightLine,
                  style: TextStyle(fontSize: 11.5, color: t.textMuted),
                ),
                const SizedBox(height: 2),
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
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          actions: [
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

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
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
