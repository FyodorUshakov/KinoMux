import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../l10n/l10n_helper.dart';
import '../../models/app_mode.dart';
import '../../models/preset.dart';
import '../../state/kino_controller.dart';
import '../../theme/kino_theme.dart';
import '../forms/audio_options.dart';
import '../forms/concat_options.dart';
import '../forms/mux_options.dart';
import '../forms/video_options.dart';

class OptionsPanel extends StatelessWidget {
  const OptionsPanel({super.key, required this.controller});

  final KinoController controller;

  Future<void> _showSavePresetDialog(BuildContext context) async {
    final l = l10nOf(context);
    final textCtrl = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.savePreset, style: const TextStyle(fontSize: 14)),
        content: SizedBox(
          width: 280,
          child: TextField(
            controller: textCtrl,
            autofocus: true,
            decoration: InputDecoration(hintText: l.presetName),
            onSubmitted: (v) => Navigator.pop(ctx, v),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, textCtrl.text),
            child: Text(l.save),
          ),
        ],
      ),
    );
    textCtrl.dispose();
    if (name != null && name.trim().isNotEmpty) {
      controller.saveCurrentAsPreset(name);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final t = kinoTokensOf(context);
    final l = l10nOf(context);
    final primary = Theme.of(context).colorScheme.primary;
    final supportsPresets =
        c.mode == AppMode.audio || c.mode == AppMode.video;
    final presets = supportsPresets ? c.presetsFor(c.mode) : const <UserPreset>[];

    return Container(
      width: 320,
      decoration: BoxDecoration(
        color: t.panelBg,
        border: Border(left: BorderSide(color: t.hairline)),
      ),
      child: Column(
        children: [
          // Header + Preset selector
          Container(
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: t.hairline)),
            ),
            child: Row(
              children: [
                Text(
                  l.panelOptions,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: t.textPrimary,
                  ),
                ),
                const Spacer(),
                if (supportsPresets) ...[
                  PopupMenuButton<String>(
                    enabled: !c.running,
                    tooltip: l.preset,
                    color: t.panelBg,
                    onSelected: (value) {
                      if (value == '__save__') {
                        _showSavePresetDialog(context);
                      } else if (value.startsWith('del:')) {
                        c.deletePreset(value.substring(4));
                      } else {
                        final found = presets.where((p) => p.id == value);
                        if (found.isNotEmpty) c.applyPreset(found.first);
                      }
                    },
                    itemBuilder: (_) => [
                      for (final p in presets)
                        PopupMenuItem<String>(
                          value: p.id,
                          height: 34,
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  p.name,
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    color: t.textPrimary,
                                  ),
                                ),
                              ),
                              if (!p.builtIn)
                                InkWell(
                                  onTap: () {
                                    Navigator.pop(context, 'del:${p.id}');
                                  },
                                  child: Icon(
                                    Icons.delete_outline,
                                    size: 14,
                                    color: t.textFaint,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      const PopupMenuDivider(height: 8),
                      PopupMenuItem<String>(
                        value: '__save__',
                        height: 34,
                        child: Row(
                          children: [
                            Icon(Icons.bookmark_add_outlined,
                                size: 15, color: primary),
                            const SizedBox(width: 8),
                            Text(
                              l.savePreset,
                              style: TextStyle(fontSize: 12.5, color: primary),
                            ),
                          ],
                        ),
                      ),
                    ],
                    child: Container(
                      height: 26,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      decoration: BoxDecoration(
                        color: t.subtleBg,
                        borderRadius: BorderRadius.circular(5),
                        border: Border.all(color: t.hairline),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            l.preset,
                            style: TextStyle(fontSize: 12, color: t.textMuted),
                          ),
                          const SizedBox(width: 3),
                          Icon(Icons.expand_more, size: 14, color: t.textMuted),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),

          // Mode-specific form body
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
              child: switch (c.mode) {
                AppMode.audio => AudioOptionsForm(controller: c),
                AppMode.video => VideoOptionsForm(controller: c),
                AppMode.mux => MuxOptionsForm(controller: c),
                AppMode.concat => ConcatOptionsForm(controller: c),
              },
            ),
          ),

          // Collapsible command preview
          Container(
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: t.hairline)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                InkWell(
                  onTap: c.toggleCommandPreview,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 7,
                    ),
                    child: Row(
                      children: [
                        Text(
                          l.commandPreview,
                          style: TextStyle(fontSize: 11.5, color: t.textMuted),
                        ),
                        const Spacer(),
                        if (c.showCommandPreview)
                          Tooltip(
                            message: l.copyCommand,
                            child: InkWell(
                              onTap: () {
                                Clipboard.setData(
                                  ClipboardData(text: c.commandPreview),
                                );
                              },
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                ),
                                child: Icon(
                                  Icons.copy_outlined,
                                  size: 13,
                                  color: t.textMuted,
                                ),
                              ),
                            ),
                          ),
                        const SizedBox(width: 4),
                        Icon(
                          c.showCommandPreview
                              ? Icons.keyboard_arrow_down
                              : Icons.keyboard_arrow_up,
                          size: 15,
                          color: t.textFaint,
                        ),
                      ],
                    ),
                  ),
                ),
                if (c.showCommandPreview)
                  Container(
                    margin: const EdgeInsets.fromLTRB(12, 0, 12, 10),
                    padding: const EdgeInsets.all(8),
                    constraints: const BoxConstraints(maxHeight: 84),
                    decoration: BoxDecoration(
                      color: t.terminalBg,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: t.hairline),
                    ),
                    child: SingleChildScrollView(
                      child: SelectableText(
                        c.commandPreview,
                        style: const TextStyle(
                          fontFamily: kMonoFont,
                          fontSize: 11,
                          height: 1.4,
                          color: Color(0xFFA6D1FF),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // Sticky execution footer
          Container(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
            decoration: BoxDecoration(
              color: t.subtleBg.withValues(alpha: 0.65),
              border: Border(top: BorderSide(color: t.hairline)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (c.mode == AppMode.audio || c.mode == AppMode.video) ...[
                  Row(
                    children: [
                      Text(
                        l.parallelJobs,
                        style: TextStyle(fontSize: 12, color: t.textMuted),
                      ),
                      const Spacer(),
                      for (final w in const [1, 2, 4, 8])
                        Padding(
                          padding: const EdgeInsets.only(left: 4),
                          child: InkWell(
                            onTap: c.running
                                ? null
                                : () => c.updateCommon(() => c.maxWorkers = w),
                            borderRadius: BorderRadius.circular(5),
                            child: Container(
                              width: 26,
                              height: 22,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: c.maxWorkers == w
                                    ? primary.withValues(alpha: 0.16)
                                    : t.panelBg,
                                borderRadius: BorderRadius.circular(5),
                                border: Border.all(
                                  color: c.maxWorkers == w
                                      ? primary.withValues(alpha: 0.45)
                                      : t.hairline,
                                ),
                              ),
                              child: Text(
                                '$w',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: c.maxWorkers == w
                                      ? primary
                                      : t.textMuted,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                ],
                SizedBox(
                  height: 34,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: c.running ? t.statusErr : primary,
                      foregroundColor: c.running
                          ? Colors.white
                          : Theme.of(context).colorScheme.onPrimary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(7),
                      ),
                      textStyle: const TextStyle(
                        fontFamily: kUiFont,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    onPressed: c.running
                        ? c.stop
                        : (c.canStart ? () => c.start() : null),
                    child: Text(c.running ? l.stop : l.start),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
