import 'package:flutter/material.dart';

import '../../l10n/l10n_helper.dart';
import '../../models/concat_settings.dart';
import '../../state/kino_controller.dart';
import '../../theme/kino_theme.dart';
import '../widgets/form_controls.dart';

class ConcatOptionsForm extends StatefulWidget {
  const ConcatOptionsForm({super.key, required this.controller});

  final KinoController controller;

  @override
  State<ConcatOptionsForm> createState() => _ConcatOptionsFormState();
}

class _ConcatOptionsFormState extends State<ConcatOptionsForm> {
  bool _extraOpen = false;

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final s = c.concat;
    final l = l10nOf(context);
    final t = kinoTokensOf(context);
    final disabled = c.running;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FieldLabel(l.modeConcat),
        PillSelector<ConcatKind>(
          options: [
            (ConcatKind.video, l.concatKindVideo),
            (ConcatKind.audio, l.concatKindAudio),
          ],
          selected: s.kind,
          disabled: disabled,
          onChanged: (v) => c.updateConcat((x) => x.kind = v),
        ),
        const SizedBox(height: 14),

        if (s.kind == ConcatKind.video) ...[
          FieldLabel(l.concatContainer),
          PillSelector<ConcatContainer>(
            options: [
              (ConcatContainer.auto, l.autoSelect),
              (ConcatContainer.mp4, 'MP4'),
              (ConcatContainer.mkv, 'MKV'),
              (ConcatContainer.mov, 'MOV'),
              (ConcatContainer.webm, 'WebM'),
              (ConcatContainer.ts, 'TS'),
            ],
            selected: s.container,
            disabled: disabled,
            onChanged: (v) => c.updateConcat((x) => x.container = v),
          ),
          const SizedBox(height: 14),
        ],

        CompactSwitchRow(
          label: l.concatReencode,
          subtitle: l.concatReencodeHint,
          value: s.reEncode,
          onChanged: disabled
              ? null
              : (v) => c.updateConcat((x) => x.reEncode = v),
        ),

        const SizedBox(height: 8),
        InkWell(
          onTap: () => setState(() => _extraOpen = !_extraOpen),
          borderRadius: BorderRadius.circular(5),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Row(
              children: [
                Text(
                  l.extraArgs,
                  style: TextStyle(fontSize: 12, color: t.textMuted),
                ),
                const Spacer(),
                Icon(
                  _extraOpen
                      ? Icons.keyboard_arrow_up
                      : Icons.keyboard_arrow_down,
                  size: 16,
                  color: t.textFaint,
                ),
              ],
            ),
          ),
        ),
        if (_extraOpen)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: TextFormField(
              initialValue: s.extraArgs,
              enabled: !disabled,
              style: const TextStyle(fontFamily: kMonoFont, fontSize: 11.5),
              decoration: InputDecoration(hintText: l.extraArgsHint),
              onChanged: (v) => c.updateConcat((x) => x.extraArgs = v),
            ),
          ),
      ],
    );
  }
}
