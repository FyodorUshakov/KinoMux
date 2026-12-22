import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../l10n/l10n_helper.dart';
import '../../models/log_style.dart';
import '../../state/kino_controller.dart';
import '../../theme/kino_theme.dart';

class StatusLogBar extends StatefulWidget {
  const StatusLogBar({super.key, required this.controller});

  final KinoController controller;

  @override
  State<StatusLogBar> createState() => _StatusLogBarState();
}

class _StatusLogBarState extends State<StatusLogBar> {
  final ScrollController _scroll = ScrollController();
  int _lastCount = 0;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.jumpTo(_scroll.position.maxScrollExtent);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    return ListenableBuilder(
      listenable: Listenable.merge([c.progressRevision, c.logRevision]),
      builder: (context, _) {
        final t = kinoTokensOf(context);
        final l = l10nOf(context);
        final primary = Theme.of(context).colorScheme.primary;

        if (c.showLog && c.logLines.length != _lastCount) {
          _lastCount = c.logLines.length;
          _scrollToBottom();
        }

        final pct = (c.overallProgress * 100).round();
        final queuedCount = c.items.length;

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (c.showLog)
              Container(
                height: 168,
                decoration: BoxDecoration(
                  color: t.terminalBg,
                  border: Border(top: BorderSide(color: t.hairlineStrong)),
                ),
                child: Column(
                  children: [
                    Container(
                      height: 30,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: const BoxDecoration(
                        border: Border(
                          bottom: BorderSide(color: Color(0x18FFFFFF)),
                        ),
                      ),
                      child: Row(
                        children: [
                          Text(
                            l.panelLog,
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: Color(0xFF949CA9),
                            ),
                          ),
                          const Spacer(),
                          _TermAction(
                            label: l.copyLog,
                            onTap: c.logLines.isEmpty
                                ? null
                                : () {
                                    Clipboard.setData(
                                      ClipboardData(text: c.logLines.join('\n')),
                                    );
                                  },
                          ),
                          const SizedBox(width: 8),
                          _TermAction(
                            label: l.clearLog,
                            onTap: c.logLines.isEmpty ? null : c.clearLog,
                          ),
                          const SizedBox(width: 8),
                          InkWell(
                            onTap: () => c.setLogVisible(false),
                            child: const Icon(
                              Icons.keyboard_arrow_down,
                              size: 16,
                              color: Color(0xFF949CA9),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: c.logLines.isEmpty
                          ? Center(
                              child: Text(
                                l.noLog,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF666E7C),
                                ),
                              ),
                            )
                          : SelectionArea(
                              child: ListView.builder(
                                controller: _scroll,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                itemCount: c.logLines.length,
                                itemBuilder: (_, i) => _LogLine(c.logLines[i]),
                              ),
                            ),
                    ),
                  ],
                ),
              ),

            // Compact 28px bottom status strip (task progress & logs only)
            Container(
              height: 28,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: t.sidebarBg,
                border: Border(top: BorderSide(color: t.hairline)),
              ),
              child: Row(
                children: [
                  if (c.running) ...[
                    SizedBox(
                      width: 90,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(2),
                        child: LinearProgressIndicator(
                          value:
                              c.overallProgress > 0 ? c.overallProgress : null,
                          minHeight: 3,
                          backgroundColor: t.hairlineStrong,
                          color: primary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      '$pct% · ${c.doneCount}/${c.totalJobs}',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: t.textMuted,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ] else if (c.totalJobs > 0 &&
                      (c.doneCount > 0 || c.failedCount > 0)) ...[
                    Text(
                      l.logDoneAll(c.doneCount, c.failedCount),
                      style: TextStyle(fontSize: 11.5, color: t.textMuted),
                    ),
                  ] else ...[
                    Text(
                      queuedCount > 0
                          ? '${l.statusReady} · ${l.itemCount(queuedCount)}'
                          : l.statusReady,
                      style: TextStyle(
                        fontSize: 11.5,
                        color: t.textFaint,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                  const Spacer(),
                  InkWell(
                    onTap: () => c.setLogVisible(!c.showLog),
                    borderRadius: BorderRadius.circular(4),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.terminal,
                            size: 13,
                            color: c.showLog ? primary : t.textMuted,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            c.logLines.isEmpty
                                ? l.showLog
                                : '${l.showLog} (${c.logLines.length})',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: c.showLog ? primary : t.textMuted,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _TermAction extends StatelessWidget {
  const _TermAction({required this.label, required this.onTap});

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11.5,
          color: onTap == null
              ? const Color(0xFF4F5663)
              : const Color(0xFF9EA6B4),
        ),
      ),
    );
  }
}

class _LogLine extends StatelessWidget {
  const _LogLine(this.raw);

  final String raw;

  @override
  Widget build(BuildContext context) {
    final tsMatch = RegExp(r'^(\[\d{2}:\d{2}:\d{2}\])\s*(.*)$').firstMatch(raw);
    final ts = tsMatch?.group(1);
    final body = tsMatch?.group(2) ?? raw;
    final kind = classifyLogLine(body);

    final bodyColor = switch (kind) {
      LogKind.error => const Color(0xFFF07178),
      LogKind.warning => const Color(0xFFFFCB6B),
      LogKind.progress => const Color(0xFF82AAFF),
      LogKind.normal =>
        body.startsWith('>') ? const Color(0xFF89DDFF) : const Color(0xFFD5DAE3),
    };

    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Text.rich(
        TextSpan(
          style: const TextStyle(
            fontFamily: kMonoFont,
            fontSize: 11.5,
            height: 1.45,
          ),
          children: [
            if (ts != null)
              TextSpan(
                text: '$ts ',
                style: const TextStyle(color: Color(0xFF5D6575)),
              ),
            TextSpan(text: body, style: TextStyle(color: bodyColor)),
          ],
        ),
      ),
    );
  }
}
