import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../../l10n/l10n_helper.dart';
import '../../state/kino_controller.dart';
import '../../theme/kino_theme.dart';
import '../widgets/form_controls.dart';

class EnginesDialog extends StatefulWidget {
  const EnginesDialog({super.key, required this.controller});

  final KinoController controller;

  @override
  State<EnginesDialog> createState() => _EnginesDialogState();
}

class _EnginesDialogState extends State<EnginesDialog> {
  late final TextEditingController _ffCtrl;
  late final TextEditingController _qaacCtrl;

  @override
  void initState() {
    super.initState();
    _ffCtrl = TextEditingController(text: widget.controller.userFfmpegDir);
    _qaacCtrl = TextEditingController(text: widget.controller.userQaacDir);
  }

  @override
  void dispose() {
    _ffCtrl.dispose();
    _qaacCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDir(TextEditingController ctrl) async {
    final dir = await FilePicker.platform.getDirectoryPath();
    if (dir != null && dir.isNotEmpty) {
      setState(() => ctrl.text = dir);
    }
  }

  Future<void> _save() async {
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
        return AlertDialog(
          title: Text(l.engines, style: const TextStyle(fontSize: 15)),
          content: SizedBox(
            width: 480,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // FFmpeg section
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
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: c.engineDetecting
                  ? null
                  : () => c.refreshEngines(forceHwProbe: true),
              child: Text(l.recheck),
            ),
            const Spacer(),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l.close),
            ),
            FilledButton(
              onPressed: c.engineDetecting
                  ? null
                  : () async {
                      await _save();
                      if (context.mounted) Navigator.pop(context);
                    },
              child: Text(l.save),
            ),
          ],
          actionsAlignment: MainAxisAlignment.end,
          backgroundColor: t.panelBg,
        );
      },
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
