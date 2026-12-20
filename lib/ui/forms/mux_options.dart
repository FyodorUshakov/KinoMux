import 'package:flutter/material.dart';

import '../../l10n/l10n_helper.dart';
import '../../models/mux_settings.dart';
import '../../state/kino_controller.dart';
import '../../theme/kino_theme.dart';
import '../widgets/form_controls.dart';

class MuxOptionsForm extends StatefulWidget {
  const MuxOptionsForm({super.key, required this.controller});

  final KinoController controller;

  @override
  State<MuxOptionsForm> createState() => _MuxOptionsFormState();
}

class _MuxOptionsFormState extends State<MuxOptionsForm> {
  bool _extraOpen = false;

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final s = c.mux;
    final l = l10nOf(context);
    final t = kinoTokensOf(context);
    final disabled = c.running;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FieldLabel(l.container),
        PillSelector<MuxContainer>(
          options: [for (final m in MuxContainer.values) (m, m.label)],
          selected: s.container,
          disabled: disabled,
          onChanged: (v) => c.updateMux((x) => x.container = v),
        ),
        const SizedBox(height: 14),
        CompactSwitchRow(
          label: l.keepOrigAudio,
          value: s.keepOriginalAudio,
          onChanged: disabled
              ? null
              : (v) => c.updateMux((x) => x.keepOriginalAudio = v),
        ),
        CompactSwitchRow(
          label: l.shortest,
          value: s.shortest,
          onChanged: disabled
              ? null
              : (v) => c.updateMux((x) => x.shortest = v),
        ),
        CompactSwitchRow(
          label: l.copyMetadata,
          value: s.copyMetadata,
          onChanged: disabled
              ? null
              : (v) => c.updateMux((x) => x.copyMetadata = v),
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
              onChanged: (v) => c.updateMux((x) => x.extraArgs = v),
            ),
          ),
      ],
    );
  }
}
