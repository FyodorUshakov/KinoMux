import 'package:flutter/material.dart';

import '../../l10n/l10n_helper.dart';
import '../../services/window_controls.dart';
import '../../state/kino_controller.dart';
import '../../theme/kino_theme.dart';
import '../../version.dart';
import 'kino_logo.dart';

/// Custom 36px integrated desktop title bar matching the app's theme surface.
class WindowTitleBar extends StatelessWidget {
  const WindowTitleBar({super.key, required this.controller});

  final KinoController controller;

  @override
  Widget build(BuildContext context) {
    final t = kinoTokensOf(context);
    final l = l10nOf(context);
    final primary = Theme.of(context).colorScheme.primary;

    return Container(
      height: 36,
      decoration: BoxDecoration(
        color: t.sidebarBg,
        border: Border(bottom: BorderSide(color: t.hairline)),
      ),
      child: Row(
        children: [
          if (WindowControls.hasMacTrafficLights) const SizedBox(width: 74),
          const SizedBox(width: 10),
          KinoLogoMark(size: 19, accentColor: primary),
          const SizedBox(width: 8),
          Text(
            kAppName,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
              letterSpacing: 0.2,
              color: t.textPrimary,
            ),
          ),
          const SizedBox(width: 10),
          Tooltip(
            message: controller.sidebarCollapsed
                ? l.expandSidebar
                : l.collapseSidebar,
            child: InkWell(
              onTap: controller.toggleSidebar,
              borderRadius: BorderRadius.circular(5),
              hoverColor: t.hoverBg,
              child: Padding(
                padding: const EdgeInsets.all(5),
                child: Icon(
                  Icons.view_sidebar_outlined,
                  size: 15,
                  color: t.textMuted,
                ),
              ),
            ),
          ),

          // Full native drag & double-click maximize region
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onPanStart: (_) => WindowControls.startDrag(),
              onDoubleTap: WindowControls.toggleMaximize,
              child: const SizedBox.expand(),
            ),
          ),

          if (WindowControls.usesCustomWindowButtons) ...[
            _WinButton(
              icon: Icons.remove,
              iconSize: 15,
              onTap: WindowControls.minimize,
            ),
            ValueListenableBuilder<bool>(
              valueListenable: WindowControls.isMaximized,
              builder: (_, maximized, _) => _WinButton(
                icon: maximized
                    ? Icons.filter_none
                    : Icons.crop_square,
                iconSize: maximized ? 12 : 14,
                onTap: WindowControls.toggleMaximize,
              ),
            ),
            _WinButton(
              icon: Icons.close,
              iconSize: 15,
              isClose: true,
              onTap: WindowControls.close,
            ),
          ],
        ],
      ),
    );
  }
}

class _WinButton extends StatefulWidget {
  const _WinButton({
    required this.icon,
    required this.iconSize,
    required this.onTap,
    this.isClose = false,
  });

  final IconData icon;
  final double iconSize;
  final VoidCallback onTap;
  final bool isClose;

  @override
  State<_WinButton> createState() => _WinButtonState();
}

class _WinButtonState extends State<_WinButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final t = kinoTokensOf(context);
    final bg = _hovered
        ? (widget.isClose ? const Color(0xFFE81123) : t.hoverBg)
        : Colors.transparent;
    final fg = _hovered && widget.isClose ? Colors.white : t.textMuted;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: Container(
          width: 44,
          height: 36,
          color: bg,
          alignment: Alignment.center,
          child: Icon(widget.icon, size: widget.iconSize, color: fg),
        ),
      ),
    );
  }
}
