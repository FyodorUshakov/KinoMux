import 'package:flutter/material.dart';

import '../../theme/kino_theme.dart';

const TextStyle kTabularStyle = TextStyle(
  fontFeatures: [FontFeature.tabularFigures()],
);

class FieldLabel extends StatelessWidget {
  const FieldLabel(this.text, {super.key, this.trailing});

  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final t = kinoTokensOf(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Text(
            text,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: t.textMuted,
            ),
          ),
          if (trailing != null) ...[
            const Spacer(),
            trailing!,
          ],
        ],
      ),
    );
  }
}

class PillSelector<T> extends StatelessWidget {
  const PillSelector({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
    this.disabled = false,
  });

  final List<(T, String)> options;
  final T selected;
  final ValueChanged<T> onChanged;
  final bool disabled;

  @override
  Widget build(BuildContext context) {
    final t = kinoTokensOf(context);
    final primary = Theme.of(context).colorScheme.primary;
    return Wrap(
      spacing: 5,
      runSpacing: 5,
      children: [
        for (final (value, label) in options)
          _PillItem(
            label: label,
            active: value == selected,
            disabled: disabled,
            primary: primary,
            tokens: t,
            onTap: () => onChanged(value),
          ),
      ],
    );
  }
}

class _PillItem extends StatelessWidget {
  const _PillItem({
    required this.label,
    required this.active,
    required this.disabled,
    required this.primary,
    required this.tokens,
    required this.onTap,
  });

  final String label;
  final bool active;
  final bool disabled;
  final Color primary;
  final KinoTokens tokens;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: active ? primary.withValues(alpha: 0.14) : tokens.subtleBg,
      borderRadius: BorderRadius.circular(6),
      child: InkWell(
        onTap: disabled ? null : onTap,
        borderRadius: BorderRadius.circular(6),
        hoverColor: tokens.hoverBg,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: active ? primary.withValues(alpha: 0.45) : tokens.hairline,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: active ? FontWeight.w500 : FontWeight.w400,
              color: active
                  ? primary
                  : (disabled ? tokens.textFaint : tokens.textPrimary),
            ),
          ),
        ),
      ),
    );
  }
}

class CompactSwitchRow extends StatelessWidget {
  const CompactSwitchRow({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.subtitle,
  });

  final String label;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final t = kinoTokensOf(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(fontSize: 12.5, color: t.textPrimary),
                ),
                if (subtitle != null && subtitle!.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 1),
                    child: Text(
                      subtitle!,
                      style: TextStyle(fontSize: 11.5, color: t.textFaint),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Transform.scale(
            scale: 0.78,
            alignment: Alignment.centerRight,
            child: Switch(
              value: value,
              onChanged: onChanged,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ),
        ],
      ),
    );
  }
}

class CompactDropdown<T> extends StatelessWidget {
  const CompactDropdown({
    super.key,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final T value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?>? onChanged;

  @override
  Widget build(BuildContext context) {
    final t = kinoTokensOf(context);
    return Container(
      height: 32,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: t.subtleBg,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: t.hairline),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isExpanded: true,
          isDense: true,
          dropdownColor: t.panelBg,
          style: TextStyle(
            fontFamily: kUiFont,
            fontSize: 12.5,
            color: t.textPrimary,
          ),
          icon: Icon(Icons.expand_more, size: 16, color: t.textMuted),
          items: items,
          onChanged: onChanged,
        ),
      ),
    );
  }
}

class InlineNotice extends StatelessWidget {
  const InlineNotice(this.text, {super.key, this.isWarning = false});

  final String text;
  final bool isWarning;

  @override
  Widget build(BuildContext context) {
    final t = kinoTokensOf(context);
    final accent = isWarning ? t.statusWarn : t.textMuted;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
      decoration: BoxDecoration(
        color: isWarning
            ? t.statusWarn.withValues(alpha: 0.08)
            : t.subtleBg,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: isWarning
              ? t.statusWarn.withValues(alpha: 0.28)
              : t.hairline,
        ),
      ),
      child: Text(
        text,
        style: TextStyle(fontSize: 11.5, color: accent, height: 1.35),
      ),
    );
  }
}

class ToolbarButton extends StatelessWidget {
  const ToolbarButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.destructive = false,
  });

  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final t = kinoTokensOf(context);
    final enabled = onPressed != null;
    final fg = !enabled
        ? t.textFaint
        : destructive
            ? t.statusErr
            : t.textPrimary;
    return Material(
      color: t.panelBg,
      borderRadius: BorderRadius.circular(6),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(6),
        hoverColor: t.hoverBg,
        child: Container(
          height: 28,
          padding: const EdgeInsets.symmetric(horizontal: 9),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: t.hairline),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 14, color: fg),
                const SizedBox(width: 5),
              ],
              Text(label, style: TextStyle(fontSize: 12, color: fg)),
            ],
          ),
        ),
      ),
    );
  }
}
