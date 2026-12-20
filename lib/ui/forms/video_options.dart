import 'package:flutter/material.dart';

import '../../l10n/l10n_helper.dart';
import '../../models/video_settings.dart';
import '../../state/kino_controller.dart';
import '../../theme/kino_theme.dart';
import '../widgets/form_controls.dart';

class VideoOptionsForm extends StatefulWidget {
  const VideoOptionsForm({super.key, required this.controller});

  final KinoController controller;

  @override
  State<VideoOptionsForm> createState() => _VideoOptionsFormState();
}

class _VideoOptionsFormState extends State<VideoOptionsForm> {
  bool _extraOpen = false;

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final s = c.video;
    final l = l10nOf(context);
    final t = kinoTokensOf(context);
    final disabled = c.running;

    final hwMatches = matchingHwEncoders(s.codec, c.hwEncoders);
    final usingHw =
        s.codec != VideoCodec.copy && s.hwAccel && hwMatches.isNotEmpty;
    final activeHwEncoder =
        hwMatches.contains(s.hwEncoder) ? s.hwEncoder : (hwMatches.isNotEmpty ? hwMatches.first : '');
    final hwPresets = usingHw ? hwPresetsFor(activeHwEncoder) : const <String>[];
    final swPresets = presetsFor(s.codec);
    final isVideoToolbox = usingHw && activeHwEncoder.contains('videotoolbox');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FieldLabel(l.videoCodec),
        PillSelector<VideoCodec>(
          options: [
            (VideoCodec.h264, 'H.264'),
            (VideoCodec.h265, 'H.265'),
            (VideoCodec.av1, 'AV1'),
            (VideoCodec.vp9, 'VP9'),
            (VideoCodec.mpeg4, 'MPEG-4'),
            (VideoCodec.copy, l.codecCopy),
          ],
          selected: s.codec,
          disabled: disabled,
          onChanged: (v) => c.updateVideo((x) {
            x.codec = v;
            final list = presetsFor(v);
            if (list.isNotEmpty && !list.contains(x.preset)) {
              x.preset = v == VideoCodec.av1 ? '8' : 'medium';
            }
          }),
        ),
        const SizedBox(height: 12),

        if (s.codec != VideoCodec.copy) ...[
          // Hardware encoding toggle & verified GPU selector
          if (s.codec == VideoCodec.h264 ||
              s.codec == VideoCodec.h265 ||
              s.codec == VideoCodec.av1) ...[
            CompactSwitchRow(
              label: l.hwAccel,
              subtitle: hwMatches.isEmpty ? l.hwNoneVerified : activeHwEncoder,
              value: usingHw,
              onChanged: disabled || hwMatches.isEmpty
                  ? null
                  : (v) => c.updateVideo((x) {
                        x.hwAccel = v;
                        if (v && hwMatches.isNotEmpty) {
                          if (!hwMatches.contains(x.hwEncoder)) {
                            x.hwEncoder = hwMatches.first;
                            x.hwPreset = defaultHwPreset(x.hwEncoder);
                          }
                        }
                      }),
            ),
            if (usingHw && hwMatches.length > 1) ...[
              const SizedBox(height: 6),
              FieldLabel(l.hwEncoder),
              CompactDropdown<String>(
                value: activeHwEncoder,
                items: [
                  for (final e in hwMatches)
                    DropdownMenuItem(value: e, child: Text(e)),
                ],
                onChanged: disabled
                    ? null
                    : (v) {
                        if (v != null) {
                          c.updateVideo((x) {
                            x.hwEncoder = v;
                            x.hwPreset = defaultHwPreset(v);
                          });
                        }
                      },
              ),
            ],
            if (usingHw && hwPresets.isNotEmpty) ...[
              const SizedBox(height: 8),
              FieldLabel(l.hwPreset),
              CompactDropdown<String>(
                value: hwPresets.contains(s.hwPreset)
                    ? s.hwPreset
                    : hwPresets.first,
                items: [
                  for (final p in hwPresets)
                    DropdownMenuItem(value: p, child: Text(p)),
                ],
                onChanged: disabled
                    ? null
                    : (v) {
                        if (v != null) c.updateVideo((x) => x.hwPreset = v);
                      },
              ),
            ],
            const SizedBox(height: 10),
          ],

          // Software preset when not using HW
          if (!usingHw && swPresets.isNotEmpty) ...[
            FieldLabel(l.encodePreset),
            CompactDropdown<String>(
              value: swPresets.contains(s.preset) ? s.preset : swPresets.first,
              items: [
                for (final p in swPresets)
                  DropdownMenuItem(value: p, child: Text(p)),
              ],
              onChanged: disabled
                  ? null
                  : (v) {
                      if (v != null) c.updateVideo((x) => x.preset = v);
                    },
            ),
            const SizedBox(height: 12),
          ],

          // Rate control
          FieldLabel(l.bitrateMode),
          PillSelector<VideoBitrateMode>(
            options: [
              if (s.codec.supportsCrf || usingHw)
                (VideoBitrateMode.crf, l.modeCrf),
              (VideoBitrateMode.cbr, l.modeCbr),
              (VideoBitrateMode.vbr, l.modeVbr),
              (VideoBitrateMode.abr, l.modeAbr),
            ],
            selected: s.bitrateMode,
            disabled: disabled,
            onChanged: (v) => c.updateVideo((x) => x.bitrateMode = v),
          ),
          const SizedBox(height: 10),

          if (s.bitrateMode == VideoBitrateMode.crf &&
              (s.codec.supportsCrf || usingHw)) ...[
            FieldLabel(
              isVideoToolbox ? l.vtQuality : l.crfQuality,
              trailing: Text(
                isVideoToolbox
                    ? '${VideoSettings.crfToVideoToolboxQ(s.crf)}'
                    : '${s.crf}',
                style: TextStyle(
                  fontSize: 12,
                  color: Theme.of(context).colorScheme.primary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
            Slider(
              value: s.crf.clamp(0, s.codec.maxCrf).toDouble(),
              min: 0,
              max: s.codec.maxCrf.toDouble(),
              divisions: s.codec.maxCrf,
              onChanged: disabled
                  ? null
                  : (v) => c.updateVideo((x) => x.crf = v.round()),
            ),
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
            Slider(
              value: s.bitrate.clamp(500, 30000).toDouble(),
              min: 500,
              max: 30000,
              divisions: 59,
              onChanged: disabled
                  ? null
                  : (v) => c.updateVideo((x) => x.bitrate = v.round()),
            ),
            if (s.bitrateMode == VideoBitrateMode.vbr) ...[
              FieldLabel(
                l.maxBitrate,
                trailing: Text(
                  '${s.maxBitrate} kbps',
                  style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(context).colorScheme.primary,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              Slider(
                value: s.maxBitrate.clamp(500, 50000).toDouble(),
                min: 500,
                max: 50000,
                divisions: 99,
                onChanged: disabled
                    ? null
                    : (v) => c.updateVideo((x) => x.maxBitrate = v.round()),
              ),
            ],
          ],
          const SizedBox(height: 10),

          // Resolution & FPS side by side
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FieldLabel(l.resolution),
                    CompactDropdown<String>(
                      value: const [
                        'keep',
                        '1920x1080',
                        '1280x720',
                        '854x480',
                        '640x360',
                        'custom',
                      ].contains(s.resolution)
                          ? s.resolution
                          : 'keep',
                      items: [
                        DropdownMenuItem(
                            value: 'keep', child: Text(l.keepOriginal)),
                        const DropdownMenuItem(
                            value: '1920x1080', child: Text('1080p')),
                        const DropdownMenuItem(
                            value: '1280x720', child: Text('720p')),
                        const DropdownMenuItem(
                            value: '854x480', child: Text('480p')),
                        const DropdownMenuItem(
                            value: '640x360', child: Text('360p')),
                        DropdownMenuItem(
                            value: 'custom', child: Text(l.customResolution)),
                      ],
                      onChanged: disabled
                          ? null
                          : (v) {
                              if (v != null) {
                                c.updateVideo((x) => x.resolution = v);
                              }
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
                    FieldLabel(l.frameRate),
                    CompactDropdown<String>(
                      value: const [
                        'keep',
                        '23.976',
                        '24',
                        '25',
                        '30',
                        '50',
                        '60',
                      ].contains(s.framerate)
                          ? s.framerate
                          : 'keep',
                      items: [
                        DropdownMenuItem(
                            value: 'keep', child: Text(l.keepOriginal)),
                        const DropdownMenuItem(
                            value: '23.976', child: Text('23.976')),
                        const DropdownMenuItem(value: '24', child: Text('24')),
                        const DropdownMenuItem(value: '25', child: Text('25')),
                        const DropdownMenuItem(value: '30', child: Text('30')),
                        const DropdownMenuItem(value: '50', child: Text('50')),
                        const DropdownMenuItem(value: '60', child: Text('60')),
                      ],
                      onChanged: disabled
                          ? null
                          : (v) {
                              if (v != null) {
                                c.updateVideo((x) => x.framerate = v);
                              }
                            },
                    ),
                  ],
                ),
              ),
            ],
          ),

          if (s.resolution == 'custom') ...[
            const SizedBox(height: 8),
            TextFormField(
              initialValue: s.customResolution,
              enabled: !disabled,
              style: const TextStyle(fontFamily: kMonoFont, fontSize: 12),
              decoration: const InputDecoration(hintText: '1920x1080'),
              onChanged: (v) =>
                  c.updateVideo((x) => x.customResolution = v.trim()),
            ),
          ],

          const SizedBox(height: 12),
        ],

        // Audio track handling
        FieldLabel(l.audioTrack),
        PillSelector<VideoAudioTrack>(
          options: [
            (VideoAudioTrack.keep, l.trackKeep),
            (VideoAudioTrack.aac, l.trackAac),
            (VideoAudioTrack.mp3, l.trackMp3),
            (VideoAudioTrack.opus, l.trackOpus),
            (VideoAudioTrack.none, l.trackNone),
          ],
          selected: s.audioTrack,
          disabled: disabled,
          onChanged: (v) => c.updateVideo((x) => x.audioTrack = v),
        ),
        if (s.audioTrack == VideoAudioTrack.aac ||
            s.audioTrack == VideoAudioTrack.mp3 ||
            s.audioTrack == VideoAudioTrack.opus) ...[
          const SizedBox(height: 8),
          FieldLabel(l.audioBitrate),
          PillSelector<int>(
            options: const [
              (128, '128k'),
              (192, '192k'),
              (256, '256k'),
              (320, '320k'),
            ],
            selected: s.audioBitrate,
            disabled: disabled,
            onChanged: (v) => c.updateVideo((x) => x.audioBitrate = v),
          ),
        ],

        const SizedBox(height: 10),
        if (s.codec != VideoCodec.copy)
          CompactSwitchRow(
            label: l.pixCompat,
            value: s.pixCompat,
            onChanged: disabled
                ? null
                : (v) => c.updateVideo((x) => x.pixCompat = v),
          ),
        CompactSwitchRow(
          label: l.copyMetadata,
          value: s.copyMetadata,
          onChanged: disabled
              ? null
              : (v) => c.updateVideo((x) => x.copyMetadata = v),
        ),

        const SizedBox(height: 6),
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
              onChanged: (v) => c.updateVideo((x) => x.extraArgs = v),
            ),
          ),
      ],
    );
  }
}
