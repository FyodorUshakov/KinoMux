import 'dart:async';

import 'package:desktop_drop/desktop_drop.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../../l10n/l10n_helper.dart';
import '../../models/app_mode.dart';
import '../../models/queue_item.dart';
import '../../services/platform_shell.dart';
import '../../state/kino_controller.dart';
import '../../theme/kino_theme.dart';
import 'drop_feedback.dart';
import 'form_controls.dart';

class QueueWorkspace extends StatefulWidget {
  const QueueWorkspace({super.key, required this.controller});

  final KinoController controller;

  @override
  State<QueueWorkspace> createState() => _QueueWorkspaceState();
}

class _QueueWorkspaceState extends State<QueueWorkspace> {
  bool _dragging = false;
  String? _dropToast;
  bool _dropToastWarning = false;
  Set<String> _recentAdded = {};
  Timer? _toastTimer;
  Timer? _flashTimer;

  @override
  void dispose() {
    _toastTimer?.cancel();
    _flashTimer?.cancel();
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
    _flashTimer?.cancel();
    setState(() {
      _dropToast = msg;
      _dropToastWarning = warn;
      _recentAdded = res.addedPaths.toSet();
    });

    _toastTimer = Timer(const Duration(milliseconds: 2200), () {
      if (mounted) setState(() => _dropToast = null);
    });
    if (res.addedPaths.isNotEmpty) {
      _flashTimer = Timer(const Duration(milliseconds: 900), () {
        if (mounted) setState(() => _recentAdded = {});
      });
    }
  }

  Future<void> _pickFiles() async {
    final c = widget.controller;
    final exts = switch (c.mode) {
      AppMode.audio => {...audioExtensions, ...videoExtensions}.toList(),
      AppMode.video => videoExtensions.toList(),
      AppMode.concat || AppMode.mux =>
        {...audioExtensions, ...videoExtensions}.toList(),
    };
    final res = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      type: FileType.custom,
      allowedExtensions: exts,
    );
    if (res == null) return;
    c.addFiles(res.paths.whereType<String>().toList());
  }

  Future<void> _pickFolder() async {
    final dir = await FilePicker.platform.getDirectoryPath();
    if (dir == null || dir.isEmpty) return;
    await widget.controller.addFolder(dir);
  }

  Future<void> _pickOutputDir() async {
    final dir = await FilePicker.platform.getDirectoryPath();
    if (dir == null || dir.isEmpty) return;
    widget.controller.updateCommon(() => widget.controller.outDir = dir);
  }

  Future<void> _handleDrop(DropDoneDetails details) async {
    final c = widget.controller;
    if (c.running) return;
    final res = await c.addDroppedPaths(
      details.files.map((e) => e.path).toList(),
    );
    _showImportFeedback(res);
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final t = kinoTokensOf(context);
    final l = l10nOf(context);
    final primary = Theme.of(context).colorScheme.primary;
    final items = c.items;

    final modeTitle = switch (c.mode) {
      AppMode.audio => l.modeAudio,
      AppMode.video => l.modeVideo,
      AppMode.mux => l.modeMux,
      AppMode.concat => l.modeConcat,
    };

    final emptyHint = switch (c.mode) {
      AppMode.audio => l.dropHintAudio,
      AppMode.video => l.dropHintVideo,
      AppMode.concat || AppMode.mux => l.dropHintConcat,
    };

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
            // Top bar
            Container(
              height: 44,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: t.canvasBg,
                border: Border(bottom: BorderSide(color: t.hairline)),
              ),
              child: Row(
                children: [
                  Text(
                    modeTitle,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w500,
                      color: t.textPrimary,
                    ),
                  ),
                  if (items.isNotEmpty) ...[
                    const SizedBox(width: 8),
                    Text(
                      l.itemCount(items.length),
                      style: TextStyle(
                        fontSize: 12,
                        color: t.textFaint,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                  const Spacer(),
                  ToolbarButton(
                    label: l.addFiles,
                    icon: Icons.add,
                    onPressed: c.running ? null : _pickFiles,
                  ),
                  const SizedBox(width: 6),
                  ToolbarButton(
                    label: l.addFolder,
                    icon: Icons.create_new_folder_outlined,
                    onPressed: c.running ? null : _pickFolder,
                  ),
                  if (c.hasFailedItems && !c.running) ...[
                    const SizedBox(width: 6),
                    ToolbarButton(
                      label: l.retryFailed,
                      icon: Icons.refresh,
                      onPressed: () => c.start(onlyFailed: true),
                    ),
                  ],
                  if (items.isNotEmpty) ...[
                    const SizedBox(width: 6),
                    ToolbarButton(
                      label: l.clearQueue,
                      onPressed: c.running ? null : c.clearQueue,
                    ),
                  ],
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
                    Tooltip(
                      message: l.resetDir,
                      child: InkWell(
                        onTap: c.running
                            ? null
                            : () => c.updateCommon(() => c.outDir = ''),
                        borderRadius: BorderRadius.circular(4),
                        child: Padding(
                          padding: const EdgeInsets.all(4),
                          child: Icon(Icons.close, size: 13, color: t.textMuted),
                        ),
                      ),
                    ),
                  const SizedBox(width: 4),
                  InkWell(
                    onTap: c.running ? null : _pickOutputDir,
                    borderRadius: BorderRadius.circular(4),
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

            // Queue list or empty drop canvas + overlay & toast
            Expanded(
              child: Stack(
                children: [
                  Positioned.fill(
                    child: items.isEmpty
                        ? _EmptyDropArea(
                            hint: emptyHint,
                            releaseHint: l.dropReleaseAdd,
                            dragging: _dragging,
                            onTap: c.running ? null : _pickFiles,
                          )
                        : c.mode == AppMode.concat
                            ? _buildConcatList(items)
                            : _buildStandardList(items),
                  ),
                  if (items.isNotEmpty)
                    Positioned.fill(
                      child: DragOverlayBanner(
                        visible: _dragging,
                        title: l.dropReleaseAppend,
                        subtitle: emptyHint,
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

  Widget _buildStandardList(List<QueueItem> items) {
    final c = widget.controller;
    final l = l10nOf(context);
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
      itemCount: items.length + 1,
      itemBuilder: (context, index) {
        if (index == items.length) {
          return _BottomDropStrip(
            label: l.dropMore,
            onTap: c.running ? null : _pickFiles,
          );
        }
        final item = items[index];
        return _QueueRow(
          item: item,
          mode: c.mode,
          running: c.running,
          highlighted: _recentAdded.contains(item.path),
          onRemove: () => c.removeAt(index),
        );
      },
    );
  }

  Widget _buildConcatList(List<QueueItem> items) {
    final c = widget.controller;
    final l = l10nOf(context);
    return Column(
      children: [
        Expanded(
          child: ReorderableListView.builder(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
            buildDefaultDragHandles: false,
            itemCount: items.length,
            onReorderItem: c.running ? (_, _) {} : c.reorderItem,
            itemBuilder: (context, index) {
              final item = items[index];
              return _QueueRow(
                key: ValueKey(item.path),
                item: item,
                mode: c.mode,
                running: c.running,
                highlighted: _recentAdded.contains(item.path),
                orderIndex: index,
                onRemove: () => c.removeAt(index),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
          child: _BottomDropStrip(
            label: l.dropMore,
            onTap: c.running ? null : _pickFiles,
          ),
        ),
      ],
    );
  }
}

class _QueueRow extends StatefulWidget {
  const _QueueRow({
    super.key,
    required this.item,
    required this.mode,
    required this.running,
    required this.onRemove,
    this.highlighted = false,
    this.orderIndex,
  });

  final QueueItem item;
  final AppMode mode;
  final bool running;
  final bool highlighted;
  final VoidCallback onRemove;
  final int? orderIndex;

  @override
  State<_QueueRow> createState() => _QueueRowState();
}

class _QueueRowState extends State<_QueueRow> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final t = kinoTokensOf(context);
    final l = l10nOf(context);
    final primary = Theme.of(context).colorScheme.primary;
    final item = widget.item;

    return ValueListenableBuilder<int>(
      valueListenable: item.revision,
      builder: (context, _, _) {
        final statusColor = switch (item.status) {
          FileStatus.done => item.hasWarning ? t.statusWarn : t.statusOk,
          FileStatus.failed => t.statusErr,
          FileStatus.running => primary,
          FileStatus.cancelled => t.textFaint,
          FileStatus.queued => t.textFaint,
        };

        final statusLabel = switch (item.status) {
          FileStatus.done =>
            item.hasWarning ? l.statusDoneWarn : l.statusDone,
          FileStatus.failed => item.detail.isNotEmpty
              ? '${l.statusFailed} (${item.detail})'
              : l.statusFailed,
          FileStatus.running => '${(item.progress * 100).round()}%',
          FileStatus.cancelled => l.statusCancelled,
          FileStatus.queued => l.statusQueued,
        };

        final bgColor = widget.highlighted
            ? primary.withValues(alpha: 0.12)
            : (_hovered ? t.hoverBg.withValues(alpha: 0.5) : t.panelBg);
        final borderColor = widget.highlighted
            ? primary.withValues(alpha: 0.65)
            : (item.status == FileStatus.running
                ? primary.withValues(alpha: 0.4)
                : t.hairline);

        return MouseRegion(
          onEnter: (_) => setState(() => _hovered = true),
          onExit: (_) => setState(() => _hovered = false),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 240),
            curve: Curves.easeOut,
            margin: const EdgeInsets.only(bottom: 5),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(7),
              border: Border.all(color: borderColor),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  child: Row(
                    children: [
                      if (widget.orderIndex != null) ...[
                        ReorderableDragStartListener(
                          index: widget.orderIndex!,
                          enabled: !widget.running,
                          child: MouseRegion(
                            cursor: widget.running
                                ? SystemMouseCursors.basic
                                : SystemMouseCursors.grab,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.drag_indicator,
                                    size: 15, color: t.textFaint),
                                SizedBox(
                                  width: 18,
                                  child: Text(
                                    '${widget.orderIndex! + 1}',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      color: t.textFaint,
                                      fontFeatures: const [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                      ],
                      Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: t.subtleBg,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: t.hairline),
                        ),
                        alignment: Alignment.center,
                        child: Icon(
                          item.isVideo
                              ? Icons.movie_outlined
                              : Icons.audiotrack_outlined,
                          size: 15,
                          color: t.textMuted,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w500,
                                color: t.textPrimary,
                              ),
                            ),
                            if (item.metaSummary.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(top: 1.5),
                                child: Text(
                                  item.metaSummary,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    color: t.textMuted,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        statusLabel,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: item.status == FileStatus.running ||
                                  item.status == FileStatus.done
                              ? FontWeight.w500
                              : FontWeight.w400,
                          color: statusColor,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      if (item.status == FileStatus.done &&
                          item.outputPath.isNotEmpty) ...[
                        const SizedBox(width: 6),
                        Tooltip(
                          message: l.revealInFolder,
                          child: InkWell(
                            onTap: () =>
                                PlatformShell.revealFile(item.outputPath),
                            borderRadius: BorderRadius.circular(4),
                            child: Padding(
                              padding: const EdgeInsets.all(4),
                              child: Icon(
                                Icons.folder_open_outlined,
                                size: 14,
                                color: t.textMuted,
                              ),
                            ),
                          ),
                        ),
                      ],
                      if (!widget.running) ...[
                        const SizedBox(width: 4),
                        Opacity(
                          opacity: _hovered ? 1.0 : 0.4,
                          child: Tooltip(
                            message: l.remove,
                            child: InkWell(
                              onTap: widget.onRemove,
                              borderRadius: BorderRadius.circular(4),
                              child: Padding(
                                padding: const EdgeInsets.all(4),
                                child: Icon(
                                  Icons.close,
                                  size: 14,
                                  color: t.textMuted,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (item.status == FileStatus.running)
                  LinearProgressIndicator(
                    value: item.progress > 0 ? item.progress : null,
                    minHeight: 2,
                    backgroundColor: t.subtleBg,
                    color: primary,
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _EmptyDropArea extends StatelessWidget {
  const _EmptyDropArea({
    required this.hint,
    required this.releaseHint,
    required this.dragging,
    required this.onTap,
  });

  final String hint;
  final String releaseHint;
  final bool dragging;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = kinoTokensOf(context);
    final primary = Theme.of(context).colorScheme.primary;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: AnimatedScale(
          duration: const Duration(milliseconds: 140),
          curve: Curves.easeOut,
          scale: dragging ? 1.025 : 1.0,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(12),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420, maxHeight: 200),
              child: DashedRoundedBorder(
                color: dragging
                    ? primary.withValues(alpha: 0.85)
                    : t.hairlineStrong,
                radius: 12,
                strokeWidth: dragging ? 1.6 : 1.2,
                backgroundColor: dragging
                    ? primary.withValues(alpha: 0.10)
                    : t.panelBg.withValues(alpha: 0.45),
                child: SizedBox(
                  width: double.infinity,
                  height: double.infinity,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 140),
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: dragging
                              ? primary.withValues(alpha: 0.16)
                              : t.subtleBg,
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: Icon(
                          dragging
                              ? Icons.file_download_outlined
                              : Icons.file_open_outlined,
                          size: 20,
                          color: dragging ? primary : t.textFaint,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Text(
                          dragging ? releaseHint : hint,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight:
                                dragging ? FontWeight.w500 : FontWeight.w400,
                            color: dragging ? primary : t.textMuted,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BottomDropStrip extends StatelessWidget {
  const _BottomDropStrip({required this.label, required this.onTap});

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = kinoTokensOf(context);
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: DashedRoundedBorder(
          color: t.hairlineStrong,
          radius: 6,
          strokeWidth: 1.0,
          dashLength: 4.0,
          gapLength: 3.5,
          child: SizedBox(
            height: 36,
            width: double.infinity,
            child: Center(
              child: Text(
                label,
                style: TextStyle(fontSize: 12, color: t.textFaint),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
