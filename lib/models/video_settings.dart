import 'dart:convert';

import 'app_mode.dart';

enum VideoCodec { h264, h265, av1, vp9, mpeg4, copy }

extension VideoCodecX on VideoCodec {
  String get label => switch (this) {
        VideoCodec.h264 => 'H.264',
        VideoCodec.h265 => 'H.265',
        VideoCodec.av1 => 'AV1',
        VideoCodec.vp9 => 'VP9',
        VideoCodec.mpeg4 => 'MPEG-4',
        VideoCodec.copy => 'Copy',
      };

  String get ffmpegName => switch (this) {
        VideoCodec.h264 => 'libx264',
        VideoCodec.h265 => 'libx265',
        VideoCodec.av1 => 'libsvtav1',
        VideoCodec.vp9 => 'libvpx-vp9',
        VideoCodec.mpeg4 => 'mpeg4',
        VideoCodec.copy => 'copy',
      };

  bool get supportsCrf =>
      this == VideoCodec.h264 ||
      this == VideoCodec.h265 ||
      this == VideoCodec.av1 ||
      this == VideoCodec.vp9;

  int get maxCrf => (this == VideoCodec.av1 || this == VideoCodec.vp9) ? 63 : 51;

  String get outputExt => this == VideoCodec.vp9 ? 'webm' : 'mp4';
}

enum VideoBitrateMode { crf, cbr, vbr, abr }

enum VideoAudioTrack { keep, aac, mp3, opus, none }

class VideoSettings {
  VideoCodec codec;
  String preset; // x264/x265: ultrafast..veryslow; AV1: 1-13
  String resolution; // keep / 1920x1080 / 1280x720 / 854x480 / 640x360 / custom
  String customResolution; // "WxH"
  VideoBitrateMode bitrateMode;
  int crf;
  int bitrate; // kbps
  int maxBitrate; // kbps (VBR)
  String framerate; // keep / number
  VideoAudioTrack audioTrack;
  int audioBitrate; // kbps
  bool copyMetadata;
  bool pixCompat; // yuv420p
  bool hwAccel;
  String hwEncoder; // e.g. h264_nvenc, hevc_videotoolbox
  String hwPreset;
  String extraArgs;

  VideoSettings({
    this.codec = VideoCodec.h264,
    this.preset = 'medium',
    this.resolution = 'keep',
    this.customResolution = '1920x1080',
    this.bitrateMode = VideoBitrateMode.crf,
    this.crf = 23,
    this.bitrate = 4000,
    this.maxBitrate = 8000,
    this.framerate = 'keep',
    this.audioTrack = VideoAudioTrack.keep,
    this.audioBitrate = 192,
    this.copyMetadata = true,
    this.pixCompat = true,
    this.hwAccel = false,
    this.hwEncoder = '',
    this.hwPreset = 'p4',
    this.extraArgs = '',
  });

  /// Converts standard CRF (0 = best, 51 = worst) into Apple VideoToolbox `-q:v`
  /// (100 = best, 1 = worst).
  static int crfToVideoToolboxQ(int crf) {
    final clamped = crf.clamp(0, 51);
    return (100 - (clamped * 99 / 51)).round().clamp(1, 100);
  }

  /// Effective WxH string, or empty when keeping original resolution.
  String get effectiveResolution {
    if (resolution == 'custom') {
      final r = customResolution.trim().toLowerCase();
      if (RegExp(r'^\d+x\d+$').hasMatch(r)) return r;
      return '';
    }
    if (resolution != 'keep') return resolution;
    return '';
  }

  /// Portrait-safe scale filter:
  /// - Preset (e.g. 1920x1080): clamps long edge to 1920 so portrait 1080x1920 stays 1080x1920.
  /// - Custom WxH: fits inside WxH while preserving aspect ratio and even dimensions.
  String? buildScaleFilter() {
    final res = effectiveResolution;
    if (res.isEmpty) return null;
    final parts = res.split('x');
    if (parts.length != 2) return null;
    final w = int.tryParse(parts[0]);
    final h = int.tryParse(parts[1]);
    if (w == null || h == null || w <= 0 || h <= 0) return null;
    if (resolution == 'custom') {
      return 'scale=$w:$h:force_original_aspect_ratio=decrease:force_divisible_by=2';
    }
    final longEdge = w >= h ? w : h;
    return "scale='if(gte(iw,ih),min(iw,$longEdge),-2)':'if(gte(iw,ih),-2,min(ih,$longEdge))'";
  }

  bool get _usingHw =>
      codec != VideoCodec.copy && hwAccel && hwEncoder.isNotEmpty;

  String outputPathFor(String input, String outDir) {
    final stem = fileStemOf(input);
    String ext;
    if (codec == VideoCodec.copy) {
      final src = extensionOf(input);
      ext = ['mp4', 'mkv', 'mov', 'webm', 'avi', 'ts', 'flv'].contains(src)
          ? src
          : 'mp4';
    } else if (_usingHw) {
      ext = 'mp4';
    } else {
      ext = codec.outputExt;
    }
    return safeOutputPath(outDir, input, stem, ext);
  }

  List<String> buildArgs(String input, String outDir) {
    final args = <String>['-hide_banner', '-y', '-i', input];
    if (copyMetadata) {
      args.addAll(['-map_metadata', '0']);
    } else {
      args.addAll(['-map_metadata', '-1']);
    }

    if (codec != VideoCodec.copy) {
      if (_usingHw) {
        args.addAll(['-c:v', hwEncoder]);
        final hwPresets = hwPresetsFor(hwEncoder);
        if (hwPresets.isNotEmpty &&
            hwPreset.isNotEmpty &&
            hwPresets.contains(hwPreset)) {
          if (hwEncoder.contains('amf')) {
            args.addAll(['-quality', hwPreset]);
          } else {
            args.addAll(['-preset', hwPreset]);
          }
        }
      } else {
        args.addAll(['-c:v', codec.ffmpegName]);
        final presetList = presetsFor(codec);
        if (presetList.isNotEmpty && preset.isNotEmpty) {
          args.addAll(['-preset', preset]);
        }
      }

      final scaleFilter = buildScaleFilter();
      if (scaleFilter != null) {
        args.addAll(['-vf', scaleFilter]);
      }
      if (framerate != 'keep') {
        args.addAll(['-r', framerate]);
      }

      if (_usingHw) {
        final enc = hwEncoder;
        switch (bitrateMode) {
          case VideoBitrateMode.crf:
            if (enc.contains('nvenc')) {
              args.addAll([
                '-rc', 'vbr',
                '-cq', crf.clamp(0, 51).toString(),
                '-b:v', '0',
              ]);
            } else if (enc.contains('qsv')) {
              args.addAll(['-global_quality', crf.clamp(0, 51).toString()]);
            } else if (enc.contains('videotoolbox')) {
              args.addAll(['-q:v', crfToVideoToolboxQ(crf).toString()]);
            } else if (enc.contains('amf')) {
              args.addAll(['-rc', 'cqp', '-qp_i', '$crf', '-qp_p', '$crf']);
            } else if (enc.contains('vaapi')) {
              args.addAll(['-qp', crf.clamp(0, 51).toString()]);
            } else {
              args.addAll(['-b:v', '${bitrate}k']);
            }
          case VideoBitrateMode.cbr:
            args.addAll(['-b:v', '${bitrate}k']);
            if (enc.contains('nvenc') || enc.contains('qsv')) {
              args.addAll([
                '-minrate', '${bitrate}k',
                '-maxrate', '${bitrate}k',
                '-bufsize', '${bitrate * 2}k',
              ]);
            }
          case VideoBitrateMode.vbr:
            args.addAll(['-b:v', '${bitrate}k']);
            if (enc.contains('nvenc') || enc.contains('qsv')) {
              args.addAll([
                '-maxrate', '${maxBitrate}k',
                '-bufsize', '${maxBitrate * 2}k',
              ]);
            }
          case VideoBitrateMode.abr:
            args.addAll(['-b:v', '${bitrate}k']);
        }
      } else if (bitrateMode == VideoBitrateMode.crf && codec.supportsCrf) {
        args.addAll(['-crf', crf.clamp(0, codec.maxCrf).toString()]);
        if (codec == VideoCodec.vp9) {
          args.addAll(['-b:v', '0']);
        }
      } else {
        switch (bitrateMode) {
          case VideoBitrateMode.cbr:
            args.addAll([
              '-b:v', '${bitrate}k',
              '-minrate', '${bitrate}k',
              '-maxrate', '${bitrate}k',
              '-bufsize', '${bitrate * 2}k',
            ]);
          case VideoBitrateMode.vbr:
            args.addAll([
              '-b:v', '${bitrate}k',
              '-maxrate', '${maxBitrate}k',
              '-bufsize', '${maxBitrate * 2}k',
            ]);
          case VideoBitrateMode.abr:
          case VideoBitrateMode.crf:
            args.addAll(['-b:v', '${bitrate}k']);
        }
      }

      // Add -pix_fmt yuv420p ONCE when requested and applicable.
      final needsPixCompat = pixCompat &&
          (_usingHw ||
              codec == VideoCodec.h264 ||
              codec == VideoCodec.h265 ||
              codec == VideoCodec.mpeg4);
      if (needsPixCompat && !hwEncoder.contains('vaapi')) {
        args.addAll(['-pix_fmt', 'yuv420p']);
      }
    } else {
      args.addAll(['-c:v', 'copy']);
    }

    switch (audioTrack) {
      case VideoAudioTrack.keep:
        args.addAll(['-c:a', 'copy']);
      case VideoAudioTrack.aac:
        args.addAll(['-c:a', 'aac', '-b:a', '${audioBitrate}k']);
      case VideoAudioTrack.mp3:
        args.addAll(['-c:a', 'libmp3lame', '-b:a', '${audioBitrate}k']);
      case VideoAudioTrack.opus:
        args.addAll(['-c:a', 'libopus', '-b:a', '${audioBitrate}k']);
      case VideoAudioTrack.none:
        args.add('-an');
    }

    args.addAll(splitExtraArgs(extraArgs));
    args.add(outputPathFor(input, outDir));
    return args;
  }

  factory VideoSettings.fromJson(Map<String, dynamic> json) {
    return VideoSettings(
      codec: VideoCodec.values.asNameMap()[json['codec']] ?? VideoCodec.h264,
      preset: json['preset'] as String? ?? 'medium',
      resolution: json['resolution'] as String? ?? 'keep',
      customResolution: json['customResolution'] as String? ?? '1920x1080',
      bitrateMode: VideoBitrateMode.values.asNameMap()[json['bitrateMode']] ??
          VideoBitrateMode.crf,
      crf: (json['crf'] as num?)?.toInt() ?? 23,
      bitrate: (json['bitrate'] as num?)?.toInt() ?? 4000,
      maxBitrate: (json['maxBitrate'] as num?)?.toInt() ?? 8000,
      framerate: json['framerate'] as String? ?? 'keep',
      audioTrack: VideoAudioTrack.values.asNameMap()[json['audioTrack']] ??
          VideoAudioTrack.keep,
      audioBitrate: (json['audioBitrate'] as num?)?.toInt() ?? 192,
      copyMetadata: json['copyMetadata'] as bool? ?? true,
      pixCompat: json['pixCompat'] as bool? ?? true,
      hwAccel: json['hwAccel'] as bool? ?? false,
      hwEncoder: json['hwEncoder'] as String? ?? '',
      hwPreset: json['hwPreset'] as String? ?? 'p4',
      extraArgs: json['extraArgs'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'codec': codec.name,
        'preset': preset,
        'resolution': resolution,
        'customResolution': customResolution,
        'bitrateMode': bitrateMode.name,
        'crf': crf,
        'bitrate': bitrate,
        'maxBitrate': maxBitrate,
        'framerate': framerate,
        'audioTrack': audioTrack.name,
        'audioBitrate': audioBitrate,
        'copyMetadata': copyMetadata,
        'pixCompat': pixCompat,
        'hwAccel': hwAccel,
        'hwEncoder': hwEncoder,
        'hwPreset': hwPreset,
        'extraArgs': extraArgs,
      };

  String encode() => jsonEncode(toJson());

  static VideoSettings decode(String raw) {
    try {
      return VideoSettings.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return VideoSettings();
    }
  }
}

List<String> presetsFor(VideoCodec codec) {
  switch (codec) {
    case VideoCodec.h264:
    case VideoCodec.h265:
      return const [
        'ultrafast', 'superfast', 'veryfast', 'faster', 'fast',
        'medium', 'slow', 'slower', 'veryslow',
      ];
    case VideoCodec.av1:
      return const [
        '1', '2', '3', '4', '5', '6', '7', '8', '9', '10', '11', '12', '13',
      ];
    default:
      return const [];
  }
}

List<String> hwPresetsFor(String hwEncoder) {
  if (hwEncoder.contains('nvenc')) {
    return const ['p1', 'p2', 'p3', 'p4', 'p5', 'p6', 'p7'];
  }
  if (hwEncoder.contains('qsv')) {
    return const [
      'veryfast', 'faster', 'fast', 'medium', 'slow', 'slower', 'veryslow',
    ];
  }
  if (hwEncoder.contains('amf')) {
    return const ['speed', 'balanced', 'quality', 'high_quality'];
  }
  return const [];
}

String defaultHwPreset(String hwEncoder) {
  if (hwEncoder.contains('nvenc')) return 'p4';
  if (hwEncoder.contains('qsv')) return 'medium';
  if (hwEncoder.contains('amf')) return 'balanced';
  return '';
}

/// Filters verified hardware encoders matching a given [VideoCodec].
List<String> matchingHwEncoders(VideoCodec codec, Set<String> verified) {
  final prefix = switch (codec) {
    VideoCodec.h264 => 'h264_',
    VideoCodec.h265 => 'hevc_',
    VideoCodec.av1 => 'av1_',
    _ => '',
  };
  if (prefix.isEmpty) return const [];
  final list = verified.where((e) => e.startsWith(prefix)).toList()..sort();
  return list;
}
