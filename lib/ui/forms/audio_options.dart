import 'dart:io';

import 'package:flutter/material.dart';

import '../../l10n/l10n_helper.dart';
import '../../models/audio_settings.dart';
import '../../state/kino_controller.dart';
import '../../theme/kino_theme.dart';
import '../widgets/form_controls.dart';

class AudioOptionsForm extends StatefulWidget {
  const AudioOptionsForm({super.key, required this.controller});

  final KinoController controller;

  @override
  State<AudioOptionsForm> createState() => _AudioOptionsFormState();
}

class _AudioOptionsFormState extends State<AudioOptionsForm> {
  bool _qaacAdvancedOpen = false;
  bool _extraOpen = false;

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final s = c.audio;
    final l = l10nOf(context);
    final t = kinoTokensOf(context);
    final disabled = c.running;

    final isAac = s.codec == AudioCodec.aac;
    final isQaac = s.usesQaac;

    final backendOptions = <(AacBackend, String)>[
      (AacBackend.ffmpeg, l.backendFfmpeg),
      if (Platform.isWindows) (AacBackend.qaac, l.backendQaac),
      if (c.aacAtSupported) (AacBackend.audioToolbox, l.backendAudioToolbox),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FieldLabel(l.codec),
        PillSelector<AudioCodec>(
          options: [for (final codec in AudioCodec.values) (codec, codec.label)],
          selected: s.codec,
          disabled: disabled,
          onChanged: (v) => c.updateAudio((x) => x.codec = v),
        ),
        const SizedBox(height: 14),

        // AAC backend switcher (FFmpeg / qaac on Windows / AudioToolbox on macOS)
        if (isAac && backendOptions.length > 1) ...[
          FieldLabel(l.aacBackend),
          PillSelector<AacBackend>(
            options: backendOptions,
            selected: s.aacBackend,
            disabled: disabled,
            onChanged: (v) => c.updateAudio((x) => x.aacBackend = v),
          ),
          const SizedBox(height: 12),
        ],

        // --- Apple qaac branch ---
        if (isQaac) ...[
          if (!c.qaacReady) ...[
            InlineNotice(l.qaacUnavailableHint, isWarning: true),
            const SizedBox(height: 10),
          ],
          if (c.items.any((i) => s.needsQaacPipe(i.path))) ...[
            InlineNotice(l.qaacPipeHint),
            const SizedBox(height: 10),
          ],

          FieldLabel(l.qaacMode),
          PillSelector<QaacMode>(
            options: [
              (QaacMode.tvbr, l.qaacTvbr),
              (QaacMode.cvbr, l.qaacCvbr),
              (QaacMode.cbr, l.qaacCbr),
              (QaacMode.abr, l.qaacAbr),
              (QaacMode.he, l.qaacHe),
            ],
            selected: s.qaacMode,
            disabled: disabled,
            onChanged: (v) => c.updateAudio((x) => x.qaacMode = v),
          ),
          const SizedBox(height: 12),

          if (s.qaacMode == QaacMode.tvbr) ...[
            FieldLabel(
              l.qaacQuality,
              trailing: Text(
                '${s.qaacQuality}',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: Theme.of(context).colorScheme.primary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
            Slider(
              value: s.qaacQuality.clamp(0, 127).toDouble(),
              min: 0,
              max: 127,
              divisions: 127,
              onChanged: disabled
                  ? null
                  : (v) => c.updateAudio((x) => x.qaacQuality = v.round()),
            ),
            PillSelector<int>(
              options: const [
                (64, '64'),
                (91, '91'),
                (100, '100'),
                (118, '118'),
                (127, '127'),
              ],
              selected: s.qaacQuality,
              disabled: disabled,
              onChanged: (v) => c.updateAudio((x) => x.qaacQuality = v),
            ),
          ] else ...[
            FieldLabel(
              l.bitrate,
              trailing: Text(
                s.qaacBitrate == 0 ? 'MAX' : '${s.qaacBitrate} kbps',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: Theme.of(context).colorScheme.primary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
            if (s.qaacBitrate > 0) ...[
              Slider(
                value: s.qaacBitrate.clamp(32, 512).toDouble(),
                min: 32,
                max: 512,
                divisions: 30,
                onChanged: disabled
                    ? null
                    : (v) => c.updateAudio((x) => x.qaacBitrate = v.round()),
              ),
              PillSelector<int>(
                options: const [
                  (96, '96k'),
                  (128, '128k'),
                  (192, '192k'),
                  (256, '256k'),
                  (320, '320k'),
                ],
                selected: s.qaacBitrate,
                disabled: disabled,
                onChanged: (v) => c.updateAudio((x) => x.qaacBitrate = v),
              ),
              const SizedBox(height: 6),
            ],
            CompactSwitchRow(
              label: l.qaacHighestBitrate,
              value: s.qaacBitrate == 0,
              onChanged: disabled
                  ? null
                  : (v) => c.updateAudio((x) => x.qaacBitrate = v ? 0 : 192),
            ),
          ],
          const SizedBox(height: 12),

          FieldLabel(l.sampleRate),
          CompactDropdown<String>(
            value: const ['keep', 'auto', '44100', '48000', '96000']
                    .contains(s.sampleRate)
                ? s.sampleRate
                : 'keep',
            items: [
              DropdownMenuItem(value: 'keep', child: Text(l.keepOriginal)),
              DropdownMenuItem(value: 'auto', child: Text(l.autoSelect)),
              const DropdownMenuItem(value: '44100', child: Text('44.1 kHz')),
              const DropdownMenuItem(value: '48000', child: Text('48 kHz')),
              const DropdownMenuItem(value: '96000', child: Text('96 kHz')),
            ],
            onChanged: disabled
                ? null
                : (v) {
                    if (v != null) c.updateAudio((x) => x.sampleRate = v);
                  },
          ),
          const SizedBox(height: 12),

          // Collapsible qaac advanced options
          InkWell(
            onTap: () => setState(() => _qaacAdvancedOpen = !_qaacAdvancedOpen),
            borderRadius: BorderRadius.circular(5),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  Text(
                    l.qaacAdvanced,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: t.textMuted,
                    ),
                  ),
                  const Spacer(),
                  Icon(
                    _qaacAdvancedOpen
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    size: 16,
                    color: t.textFaint,
                  ),
                ],
              ),
            ),
          ),
          if (_qaacAdvancedOpen) ...[
            CompactSwitchRow(
              label: l.qaacCopyArtwork,
              value: s.qaacCopyArtwork,
              onChanged: disabled
                  ? null
                  : (v) => c.updateAudio((x) => x.qaacCopyArtwork = v),
            ),
            CompactSwitchRow(
              label: l.qaacSmartPadding,
              value: s.qaacSmartPadding,
              onChanged: disabled
                  ? null
                  : (v) => c.updateAudio((x) => x.qaacSmartPadding = v),
            ),
            CompactSwitchRow(
              label: l.qaacThreading,
              value: s.qaacThreading,
              onChanged: disabled
                  ? null
                  : (v) => c.updateAudio((x) => x.qaacThreading = v),
            ),
            CompactSwitchRow(
              label: l.qaacNice,
              value: s.qaacNice,
              onChanged: disabled
                  ? null
                  : (v) => c.updateAudio((x) => x.qaacNice = v),
            ),
            CompactSwitchRow(
              label: l.qaacNormalize,
              value: s.qaacNormalize,
              onChanged: disabled
                  ? null
                  : (v) => c.updateAudio((x) => x.qaacNormalize = v),
            ),
            CompactSwitchRow(
              label: l.qaacLimiter,
              value: s.qaacLimiter,
              onChanged: disabled
                  ? null
                  : (v) => c.updateAudio((x) => x.qaacLimiter = v),
            ),
            CompactSwitchRow(
              label: l.qaacVerbose,
              value: s.qaacVerbose,
              onChanged: disabled
                  ? null
                  : (v) => c.updateAudio((x) => x.qaacVerbose = v),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FieldLabel(l.qaacLowpass),
                      TextFormField(
                        key: ValueKey('lp-${s.qaacLowpass}'),
                        initialValue:
                            s.qaacLowpass > 0 ? '${s.qaacLowpass}' : '',
                        enabled: !disabled,
                        style: const TextStyle(fontSize: 12),
                        decoration: const InputDecoration(hintText: '0'),
                        onChanged: (v) {
                          final n = int.tryParse(v.trim()) ?? 0;
                          c.updateAudio((x) => x.qaacLowpass = n.clamp(0, 48000));
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FieldLabel(l.qaacGain),
                      TextFormField(
                        key: ValueKey('gain-${s.qaacGain}'),
                        initialValue: s.qaacGain != 0
                            ? s.qaacGain.toStringAsFixed(1)
                            : '',
                        enabled: !disabled,
                        style: const TextStyle(fontSize: 12),
                        decoration: const InputDecoration(hintText: '0.0'),
                        onChanged: (v) {
                          final n = double.tryParse(v.trim()) ?? 0;
                          c.updateAudio((x) => x.qaacGain = n.clamp(-30, 30));
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            FieldLabel(l.qaacDrc),
            TextFormField(
              key: ValueKey('drc-${s.qaacDrc}'),
              initialValue: s.qaacDrc,
              enabled: !disabled,
              style: const TextStyle(fontSize: 12),
              decoration: InputDecoration(hintText: l.qaacDrcHint),
              onChanged: (v) => c.updateAudio((x) => x.qaacDrc = v.trim()),
            ),
          ],
        ] else ...[
          // --- Standard FFmpeg / AudioToolbox branch ---
          if (!s.codec.supportsCoverArt) ...[
            InlineNotice(l.coverNotSupported),
            const SizedBox(height: 12),
          ],

          if (s.codec.isLossless) ...[
            FieldLabel(l.bitDepth),
            PillSelector<int>(
              options: const [
                (16, '16-bit'),
                (24, '24-bit'),
                (32, '32-bit'),
              ],
              selected: s.bitDepth,
              disabled: disabled,
              onChanged: (v) => c.updateAudio((x) => x.bitDepth = v),
            ),
            if (s.codec == AudioCodec.flac) ...[
              const SizedBox(height: 12),
              FieldLabel(
                l.flacCompression,
                trailing: Text(
                  '${s.flacCompression}',
                  style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(context).colorScheme.primary,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              Slider(
                value: s.flacCompression.clamp(0, 8).toDouble(),
                min: 0,
                max: 8,
                divisions: 8,
                onChanged: disabled
                    ? null
                    : (v) =>
                        c.updateAudio((x) => x.flacCompression = v.round()),
              ),
            ],
          ] else ...[
            FieldLabel(l.bitrateMode),
            PillSelector<AudioBitrateMode>(
              options: [
                (AudioBitrateMode.cbr, l.modeCbr),
                (AudioBitrateMode.vbr, l.modeVbr),
                if (s.codec == AudioCodec.mp3)
                  (AudioBitrateMode.abr, l.modeAbr),
              ],
              selected: s.bitrateMode,
              disabled: disabled,
              onChanged: (v) => c.updateAudio((x) => x.bitrateMode = v),
            ),
            const SizedBox(height: 12),

            if (s.bitrateMode == AudioBitrateMode.vbr &&
                s.codec != AudioCodec.opus) ...[
              _buildVbrControl(context, c, s, l, disabled),
            ] else ...[
              FieldLabel(
                l.bitrate,
                trailing: Text(
                  '${s.bitrate} kbps',
                  style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(context).colorScheme.primary,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              PillSelector<int>(
                options: const [
                  (96, '96k'),
                  (128, '128k'),
                  (160, '160k'),
                  (192, '192k'),
                  (256, '256k'),
                  (320, '320k'),
                ],
                selected: s.bitrate,
                disabled: disabled,
                onChanged: (v) => c.updateAudio((x) => x.bitrate = v),
              ),
            ],
          ],

          const SizedBox(height: 12),
          FieldLabel(l.sampleRate),
          CompactDropdown<String>(
            value: const ['keep', '44100', '48000', '88200', '96000', '192000']
                    .contains(s.sampleRate)
                ? s.sampleRate
                : 'keep',
            items: [
              DropdownMenuItem(value: 'keep', child: Text(l.keepOriginal)),
              const DropdownMenuItem(value: '44100', child: Text('44.1 kHz')),
              const DropdownMenuItem(value: '48000', child: Text('48 kHz')),
              const DropdownMenuItem(value: '88200', child: Text('88.2 kHz')),
              const DropdownMenuItem(value: '96000', child: Text('96 kHz')),
              const DropdownMenuItem(value: '192000', child: Text('192 kHz')),
            ],
            onChanged: disabled
                ? null
                : (v) {
                    if (v != null) c.updateAudio((x) => x.sampleRate = v);
                  },
          ),
          const SizedBox(height: 10),
          CompactSwitchRow(
            label: l.copyMetadata,
            value: s.copyMetadata,
            onChanged: disabled
                ? null
                : (v) => c.updateAudio((x) => x.copyMetadata = v),
          ),
        ],

        const SizedBox(height: 8),
        _ExtraArgsField(
          open: _extraOpen,
          value: s.extraArgs,
          disabled: disabled,
          onToggle: () => setState(() => _extraOpen = !_extraOpen),
          onChanged: (v) => c.updateAudio((x) => x.extraArgs = v),
        ),
      ],
    );
  }

  Widget _buildVbrControl(
    BuildContext context,
    KinoController c,
    AudioSettings s,
    AppLocalizations l,
    bool disabled,
  ) {
    final (min, max, divs, labelVal) = switch (s.codec) {
      AudioCodec.aac when s.aacBackend == AacBackend.audioToolbox => (
        0.0,
        14.0,
        14,
        '${s.vbrQuality.round().clamp(0, 14)}'
      ),
      AudioCodec.aac => (
        0.1,
        2.0,
        19,
        s.vbrQuality.clamp(0.1, 2.0).toStringAsFixed(1)
      ),
      AudioCodec.mp3 => (
        0.0,
        9.0,
        9,
        'V${s.vbrQuality.round().clamp(0, 9)}'
      ),
      AudioCodec.vorbis => (
        0.0,
        10.0,
        10,
        'q${s.vbrQuality.round().clamp(0, 10)}'
      ),
      _ => (0.0, 9.0, 9, '${s.vbrQuality.round()}'),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FieldLabel(
          l.vbrQuality,
          trailing: Text(
            labelVal,
            style: TextStyle(
              fontSize: 12,
              color: Theme.of(context).colorScheme.primary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
        Slider(
          value: s.vbrQuality.clamp(min, max),
          min: min,
          max: max,
          divisions: divs,
          onChanged: disabled
              ? null
              : (v) => c.updateAudio((x) => x.vbrQuality = v),
        ),
      ],
    );
  }
}

class _ExtraArgsField extends StatelessWidget {
  const _ExtraArgsField({
    required this.open,
    required this.value,
    required this.disabled,
    required this.onToggle,
    required this.onChanged,
  });

  final bool open;
  final String value;
  final bool disabled;
  final VoidCallback onToggle;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = l10nOf(context);
    final t = kinoTokensOf(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InkWell(
          onTap: onToggle,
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
                  open ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                  size: 16,
                  color: t.textFaint,
                ),
              ],
            ),
          ),
        ),
        if (open)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: TextFormField(
              initialValue: value,
              enabled: !disabled,
              style: const TextStyle(fontFamily: kMonoFont, fontSize: 11.5),
              decoration: InputDecoration(hintText: l.extraArgsHint),
              onChanged: onChanged,
            ),
          ),
      ],
    );
  }
}
