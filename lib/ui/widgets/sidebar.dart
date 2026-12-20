import 'package:flutter/material.dart';

import '../../l10n/l10n_helper.dart';
import '../../models/app_mode.dart';
import '../../state/kino_controller.dart';
import '../../theme/kino_theme.dart';
import '../../version.dart';

class KinoSidebar extends StatelessWidget {
  const KinoSidebar({
    super.key,
    required this.controller,
    required this.onOpenEngines,
    required this.onOpenAppearance,
    required this.onOpenSettings,
  });

  final KinoController controller;
  final VoidCallback onOpenEngines;
  final VoidCallback onOpenAppearance;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final t = kinoTokensOf(context);
    final l = l10nOf(context);
    final primary = Theme.of(context).colorScheme.primary;
    final collapsed = controller.sidebarCollapsed;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 140),
      curve: Curves.easeOut,
      width: collapsed ? 52 : 184,
      decoration: BoxDecoration(
        color: t.sidebarBg,
        border: Border(right: BorderSide(color: t.hairline)),
      ),
      child: Column(
        children: [
          // Brand header
          SizedBox(
            height: 44,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: collapsed ? 8 : 12),
              child: Row(
                mainAxisAlignment: collapsed
                    ? MainAxisAlignment.center
                    : MainAxisAlignment.spaceBetween,
                children: [
                  if (!collapsed)
                    Expanded(
                      child: Row(
                        children: [
                          _BrandMark(primary: primary),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              kAppName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w500,
                                letterSpacing: 0.2,
                                color: t.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  Tooltip(
                    message: collapsed ? l.expandSidebar : l.collapseSidebar,
                    child: InkWell(
                      onTap: controller.toggleSidebar,
                      borderRadius: BorderRadius.circular(5),
                      child: Padding(
                        padding: const EdgeInsets.all(5),
                        child: Icon(
                          collapsed
                              ? Icons.view_sidebar_outlined
                              : Icons.keyboard_double_arrow_left,
                          size: 16,
                          color: t.textMuted,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Divider(height: 1, color: t.hairline),

          // Mode navigation
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(6, 8, 6, 8),
              child: Column(
                children: [
                  for (final m in AppMode.values)
                    _NavItem(
                      icon: _modeIcon(m),
                      label: _modeLabel(l, m),
                      active: controller.mode == m,
                      collapsed: collapsed,
                      disabled: controller.running,
                      badge: _badgeCount(m),
                      onTap: () => controller.setMode(m),
                    ),
                ],
              ),
            ),
          ),

          Divider(height: 1, color: t.hairline),

          // Bottom utility items
          Padding(
            padding: const EdgeInsets.fromLTRB(6, 6, 6, 8),
            child: Column(
              children: [
                _EngineStatusItem(
                  controller: controller,
                  collapsed: collapsed,
                  onTap: onOpenEngines,
                ),
                _FooterItem(
                  icon: Icons.palette_outlined,
                  label: l.appearance,
                  collapsed: collapsed,
                  onTap: onOpenAppearance,
                ),
                _FooterItem(
                  icon: Icons.settings_outlined,
                  label: l.settings,
                  collapsed: collapsed,
                  onTap: onOpenSettings,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  int _badgeCount(AppMode m) {
    if (m == AppMode.mux) {
      return controller.muxVideoFile.isNotEmpty ? 1 : 0;
    }
    return m == controller.mode ? controller.items.length : 0;
  }

  IconData _modeIcon(AppMode m) => switch (m) {
        AppMode.audio => Icons.audiotrack_outlined,
        AppMode.video => Icons.movie_outlined,
        AppMode.mux => Icons.layers_outlined,
        AppMode.concat => Icons.view_carousel_outlined,
      };

  String _modeLabel(AppLocalizations l, AppMode m) => switch (m) {
        AppMode.audio => l.modeAudio,
        AppMode.video => l.modeVideo,
        AppMode.mux => l.modeMux,
        AppMode.concat => l.modeConcat,
      };
}

class _BrandMark extends StatelessWidget {
  const _BrandMark({required this.primary});

  final Color primary;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        color: primary,
        borderRadius: BorderRadius.circular(5),
      ),
      alignment: Alignment.center,
      child: Text(
        'K',
        style: TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          color: Theme.of(context).colorScheme.onPrimary,
          height: 1,
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.active,
    required this.collapsed,
    required this.disabled,
    required this.badge,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool active;
  final bool collapsed;
  final bool disabled;
  final int badge;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = kinoTokensOf(context);
    final primary = Theme.of(context).colorScheme.primary;
    final fg = active ? primary : (disabled ? t.textFaint : t.textMuted);

    final row = Material(
      color: active ? primary.withValues(alpha: 0.12) : Colors.transparent,
      borderRadius: BorderRadius.circular(6),
      child: InkWell(
        onTap: disabled ? null : onTap,
        borderRadius: BorderRadius.circular(6),
        hoverColor: t.hoverBg,
        child: Container(
          height: 34,
          padding: EdgeInsets.symmetric(horizontal: collapsed ? 0 : 10),
          alignment: collapsed ? Alignment.center : Alignment.centerLeft,
          child: collapsed
              ? Icon(icon, size: 17, color: fg)
              : Row(
                  children: [
                    Icon(icon, size: 16, color: fg),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight:
                              active ? FontWeight.w500 : FontWeight.w400,
                          color: active ? t.textPrimary : fg,
                        ),
                      ),
                    ),
                    if (badge > 0)
                      Text(
                        '$badge',
                        style: TextStyle(
                          fontSize: 11,
                          color: t.textFaint,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                  ],
                ),
        ),
      ),
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: collapsed ? Tooltip(message: label, child: row) : row,
    );
  }
}

class _EngineStatusItem extends StatelessWidget {
  const _EngineStatusItem({
    required this.controller,
    required this.collapsed,
    required this.onTap,
  });

  final KinoController controller;
  final bool collapsed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = kinoTokensOf(context);
    final l = l10nOf(context);
    final ok = controller.ffmpegReady;
    final dotColor = controller.engineDetecting
        ? t.statusWarn
        : (ok ? t.statusOk : t.statusErr);
    final label = controller.engineDetecting
        ? l.detecting
        : (ok ? l.engineReady : l.engineMissing);

    final tooltipText = [
      'FFmpeg: ${controller.ffmpegReady ? controller.ffmpegDir : l.unavailable}',
      if (controller.qaacReady) 'qaac: ${controller.qaacDir}',
    ].join('\n');

    return Tooltip(
      message: tooltipText,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(6),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(6),
          hoverColor: t.hoverBg,
          child: Container(
            height: 30,
            padding: EdgeInsets.symmetric(horizontal: collapsed ? 0 : 10),
            alignment: collapsed ? Alignment.center : Alignment.centerLeft,
            child: collapsed
                ? Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: dotColor,
                      shape: BoxShape.circle,
                    ),
                  )
                : Row(
                    children: [
                      Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: dotColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 12, color: t.textMuted),
                        ),
                      ),
                      if (controller.qaacReady)
                        Text(
                          'qaac',
                          style: TextStyle(fontSize: 10.5, color: t.textFaint),
                        ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

class _FooterItem extends StatelessWidget {
  const _FooterItem({
    required this.icon,
    required this.label,
    required this.collapsed,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool collapsed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = kinoTokensOf(context);
    final item = Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(6),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        hoverColor: t.hoverBg,
        child: Container(
          height: 30,
          padding: EdgeInsets.symmetric(horizontal: collapsed ? 0 : 10),
          alignment: collapsed ? Alignment.center : Alignment.centerLeft,
          child: collapsed
              ? Icon(icon, size: 16, color: t.textMuted)
              : Row(
                  children: [
                    Icon(icon, size: 15, color: t.textMuted),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 12, color: t.textMuted),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
    return collapsed ? Tooltip(message: label, child: item) : item;
  }
}
