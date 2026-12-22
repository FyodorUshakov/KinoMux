import 'dart:async';

import 'package:desktop_drop/desktop_drop.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../../l10n/l10n_helper.dart';
import '../../models/app_mode.dart';
import '../../state/kino_controller.dart';
import '../../theme/kino_theme.dart';
import 'drop_feedback.dart';
import 'form_controls.dart';

class MuxWorkspace extends StatefulWidget {
  const MuxWorkspace({super.key, required this.controller});

  final KinoController controller;

  @override
  State<MuxWorkspace> createState() => _MuxWorkspaceState();
}

class _MuxWorkspaceState extends State<MuxWorkspace> {
  bool _dragging = false;
  String? _dropToast;
  bool _dropToastWarning = false;
  Timer? _toastTimer;

  @override
  void dispose() {
    _toastTimer?.cancel();
    super.dispose();
  }

  void _showImportFeedback(DropImportResult res) {
    if (!mounted) return;
    final l = l10nOf(context);
    final String msg;
    final bool warn;
    if (res.added > 0 && res.skipped > 0) {
      msg = l.dropAddedWithSkipped(res.added, res.skipped);
      warn = false;
    } else if (res.added > 0) {
      msg = l.dropAddedCount(res.added);
      warn = false;
    } else {
      msg = l.dropNoSupported;
      warn = true;
    }
    _toastTimer?.cancel();
    setState(() {
      _dropToast = msg;
      _dropToastWarning = warn;
    });
    _toastTimer = Timer(const Duration(milliseconds: 2200), () {
      if (mounted) setState(() => _dropToast = null);
    });
  }

  Future<void> _pickVideo() async {
    final res = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: videoExtensions.toList(),
    );
    final path = res?.files.single.path;
    if (path != null) widget.controller.setMuxVideo(path);
  }

  Future<void> _pickAudio() async {
    final res = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      type: FileType.custom,
      allowedExtensions: audioExtensions.toList(),
    );
    if (res == null) return;
    for (final p in res.paths.whereType<String>()) {
      widget.controller.addMuxAudio(p);
    }
  }

  Future<void> _pickSubtitles() async {
    final res = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      type: FileType.custom,
      allowedExtensions: subtitleExtensions.toList(),
    );
    if (res == null) return;
    for (final p in res.paths.whereType<String>()) {
      widget.controller.addMuxSubtitle(p);
    }
  }

  Future<void> _pickOutputDir() async {
    final dir = await FilePicker.platform.getDirectoryPath();
    if (dir == null || dir.isEmpty) return;
    widget.controller.updateCommon(() => widget.controller.outDir = dir);
  }

  Future<void> _handleDrop(DropDoneDetails d) async {
    final c = widget.controller;
    if (c.running) return;
    final res = await c.addDroppedPaths(d.files.map((e) => e.path).toList());
    _showImportFeedback(res);
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final t = kinoTokensOf(context);
    final l = l10nOf(context);
    final primary = Theme.of(context).colorScheme.primary;

    return DropTarget(
      enable: !c.running,
      onDragEntered: (_) {
        if (!c.running) setState(() => _dragging = true);
      },
      onDragExited: (_) => setState(() => _dragging = false),
      onDragDone: (d) {
        setState(() => _dragging = false);
        _handleDrop(d);
      },
      child: Container(
        color: t.canvasBg,
        child: Column(
          children: [
            Container(
              height: 44,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: t.hairline)),
              ),
              child: Row(
                children: [
                  Text(
                    l.modeMux,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w500,
                      color: t.textPrimary,
                    ),
                  ),
                  const Spacer(),
                  if (c.muxVideoFile.isNotEmpty ||
                      c.muxAudioFiles.isNotEmpty ||
                      c.muxSubtitleFiles.isNotEmpty)
                    ToolbarButton(
                      label: l.clearQueue,
                      onPressed: c.running ? null : c.clearQueue,
                    ),
                ],
              ),
            ),

            // Output directory bar
            Container(
              height: 34,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: t.panelBg.withValues(alpha: 0.45),
                border: Border(bottom: BorderSide(color: t.hairline)),
              ),
              child: Row(
                children: [
                  Icon(Icons.folder_outlined, size: 14, color: t.textFaint),
                  const SizedBox(width: 6),
                  Text(
                    '${l.outputDir}:',
                    style: TextStyle(fontSize: 12, color: t.textMuted),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      c.outDir.isEmpty ? l.sameAsSource : c.outDir,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: c.outDir.isEmpty ? t.textFaint : t.textPrimary,
                      ),
                    ),
                  ),
                  if (c.outDir.isNotEmpty)
                    InkWell(
                      onTap: c.running
                          ? null
                          : () => c.updateCommon(() => c.outDir = ''),
                      child: Padding(
                        padding: const EdgeInsets.all(4),
                        child: Icon(Icons.close, size: 13, color: t.textMuted),
                      ),
                    ),
                  const SizedBox(width: 4),
                  InkWell(
                    onTap: c.running ? null : _pickOutputDir,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 3,
                      ),
                      child: Text(
                        l.browse,
                        style: TextStyle(
                          fontSize: 12,
                          color: c.running ? t.textFaint : primary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: Stack(
                children: [
                  Positioned.fill(
                    child: ListView(
                      padding: const EdgeInsets.all(14),
                      children: [
                        // Video track section
                        _TrackSection(
                          title: l.muxVideoTrack,
                          actionLabel: l.selectFile,
                          onAction: c.running ? null : _pickVideo,
                          child: c.muxVideoFile.isEmpty
                              ? Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 12),
                                  child: Text(
                                    l.muxEmptyVideo,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: t.textFaint,
                                    ),
                                  ),
                                )
                              : _TrackFileRow(
                                  path: c.muxVideoFile,
                                  icon: Icons.movie_outlined,
                                  onRemove: c.running
                                      ? null
                                      : () => c.setMuxVideo(''),
                                ),
                        ),
                        const SizedBox(height: 10),

                        // Audio tracks section
                        _TrackSection(
                          title: l.muxAudioTracks,
                          subtitle: l.muxOptional,
                          actionLabel: l.addTrack,
                          onAction: c.running ? null : _pickAudio,
                          child: c.muxAudioFiles.isEmpty
                              ? Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 10),
                                  child: Text(
                                    '—',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: t.textFaint,
                                    ),
                                  ),
                                )
                              : Column(
                                  children: [
                                    for (var i = 0;
                                        i < c.muxAudioFiles.length;
                                        i++)
                                      _TrackFileRow(
                                        path: c.muxAudioFiles[i],
                                        icon: Icons.audiotrack_outlined,
                                        onRemove: c.running
                                            ? null
                                            : () => c.removeMuxAudioAt(i),
                                      ),
                                  ],
                                ),
                        ),
                        const SizedBox(height: 10),

                        // Subtitle tracks section
                        _TrackSection(
                          title: l.muxSubTracks,
                          subtitle: 'SRT / ASS / VTT / SUP',
                          actionLabel: l.addTrack,
                          onAction: c.running ? null : _pickSubtitles,
                          child: c.muxSubtitleFiles.isEmpty
                              ? Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 10),
                                  child: Text(
                                    '—',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: t.textFaint,
                                    ),
                                  ),
                                )
                              : Column(
                                  children: [
                                    for (var i = 0;
                                        i < c.muxSubtitleFiles.length;
                                        i++)
                                      _TrackFileRow(
                                        path: c.muxSubtitleFiles[i],
                                        icon: Icons.subtitles_outlined,
                                        onRemove: c.running
                                            ? null
                                            : () => c.removeMuxSubtitleAt(i),
                                      ),
                                  ],
                                ),
                        ),
                      ],
                    ),
                  ),
                  Positioned.fill(
                    child: DragOverlayBanner(
                      visible: _dragging,
                      title: l.dropReleaseAppend,
                      subtitle:
                          '${l.muxVideoTrack} · ${l.muxAudioTracks} · ${l.muxSubTracks}',
                    ),
                  ),
                  Positioned.fill(
                    child: DropFeedbackToast(
                      message: _dropToast,
                      isWarning: _dropToastWarning,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TrackSection extends StatelessWidget {
  const _TrackSection({
    required this.title,
    required this.actionLabel,
    required this.onAction,
    required this.child,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final String actionLabel;
  final VoidCallback? onAction;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = kinoTokensOf(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: t.panelBg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: t.hairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                  color: t.textPrimary,
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(width: 8),
                Text(
                  subtitle!,
                  style: TextStyle(fontSize: 11.5, color: t.textFaint),
                ),
              ],
              const Spacer(),
              ToolbarButton(label: actionLabel, onPressed: onAction),
            ],
          ),
          const SizedBox(height: 6),
          child,
        ],
      ),
    );
  }
}

class _TrackFileRow extends StatelessWidget {
  const _TrackFileRow({
    required this.path,
    required this.icon,
    required this.onRemove,
  });

  final String path;
  final IconData icon;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final t = kinoTokensOf(context);
    return Container(
      margin: const EdgeInsets.only(top: 5),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: t.subtleBg,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: t.hairline),
      ),
      child: Row(
        children: [
          Icon(icon, size: 15, color: t.textMuted),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  fileNameOf(path),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12.5, color: t.textPrimary),
                ),
                Text(
                  path,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 11, color: t.textFaint),
                ),
              ],
            ),
          ),
          if (onRemove != null)
            InkWell(
              onTap: onRemove,
              borderRadius: BorderRadius.circular(4),
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: Icon(Icons.close, size: 14, color: t.textMuted),
              ),
            ),
        ],
      ),
    );
  }
}
