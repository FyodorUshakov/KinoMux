import 'dart:convert';
import 'dart:io';

import 'app_mode.dart';

enum AudioCodec { aac, mp3, flac, alac, wav, opus, vorbis }

extension AudioCodecX on AudioCodec {
  String get label => switch (this) {
        AudioCodec.aac => 'AAC',
        AudioCodec.mp3 => 'MP3',
        AudioCodec.flac => 'FLAC',
        AudioCodec.alac => 'ALAC',
        AudioCodec.wav => 'WAV',
        AudioCodec.opus => 'Opus',
        AudioCodec.vorbis => 'Vorbis',
      };

  String get ffmpegName => switch (this) {
        AudioCodec.aac => 'aac',
        AudioCodec.mp3 => 'libmp3lame',
        AudioCodec.flac => 'flac',
        AudioCodec.alac => 'alac',
        AudioCodec.wav => 'pcm_s16le',
        AudioCodec.opus => 'libopus',
        AudioCodec.vorbis => 'libvorbis',
      };

  bool get isLossless =>
      this == AudioCodec.flac ||
      this == AudioCodec.alac ||
      this == AudioCodec.wav;

  bool get supportsCoverArt =>
      this == AudioCodec.aac ||
      this == AudioCodec.mp3 ||
      this == AudioCodec.flac ||
      this == AudioCodec.alac;

  String get outputExt => switch (this) {
        AudioCodec.aac => 'm4a',
        AudioCodec.mp3 => 'mp3',
        AudioCodec.flac => 'flac',
        AudioCodec.alac => 'm4a',
        AudioCodec.wav => 'wav',
        AudioCodec.opus => 'opus',
        AudioCodec.vorbis => 'ogg',
      };
}

enum AudioBitrateMode { cbr, vbr, abr }

/// AAC encoding backend selection.
enum AacBackend { ffmpeg, qaac, audioToolbox }

/// qaac rate control modes (from qaac_GUI_Flutter).
enum QaacMode { tvbr, cvbr, cbr, abr, he }

class AudioSettings {
  AudioCodec codec;
  String sampleRate; // keep / auto / Hz
  bool copyMetadata;
  int bitDepth; // 16 / 24 / 32
  int flacCompression; // 0-8
  AudioBitrateMode bitrateMode;
  int bitrate; // kbps
  double vbrQuality; // MP3 0-9, AAC 0.1-2.0, Vorbis 0-10

  // AAC backend & Apple qaac options
  AacBackend aacBackend;
  QaacMode qaacMode;
  int qaacQuality; // TVBR 0-127
  int qaacBitrate; // kbps, 0 = highest
  int qaacLowpass; // Hz, 0 = off
  double qaacGain; // dB, 0 = off
  bool qaacNormalize;
  bool qaacLimiter;
  String qaacDrc;
  bool qaacCopyArtwork;
  bool qaacSmartPadding;
  bool qaacThreading;
  bool qaacNice;
  bool qaacVerbose;

  String extraArgs;

  AudioSettings({
    this.codec = AudioCodec.aac,
    this.sampleRate = 'keep',
    this.copyMetadata = true,
    this.bitDepth = 16,
    this.flacCompression = 5,
    this.bitrateMode = AudioBitrateMode.cbr,
    this.bitrate = 192,
    this.vbrQuality = 5,
    this.aacBackend = AacBackend.ffmpeg,
    this.qaacMode = QaacMode.tvbr,
    this.qaacQuality = 91,
    this.qaacBitrate = 192,
    this.qaacLowpass = 0,
    this.qaacGain = 0,
    this.qaacNormalize = false,
    this.qaacLimiter = false,
    this.qaacDrc = '',
    this.qaacCopyArtwork = true,
    this.qaacSmartPadding = true,
    this.qaacThreading = true,
    this.qaacNice = false,
    this.qaacVerbose = false,
    this.extraArgs = '',
  });

  static const int opusMonoMaxKbps = 256;

  static int? opusClampForChannels(int bitrateKbps, String? channels) {
    final mono = channels == 'mono' || channels == '1';
    if (!mono || bitrateKbps <= opusMonoMaxKbps) return null;
    return opusMonoMaxKbps;
  }

  /// Whether this configuration actively routes through qaac64.exe.
  bool get usesQaac =>
      codec == AudioCodec.aac && aacBackend == AacBackend.qaac;

  /// Whether this input needs an FFmpeg -> WAV pipe before feeding qaac.
  bool needsQaacPipe(String input) => !isQaacNativeExtension(input);

  String get outputExt => codec.outputExt;

  String outputPathFor(String input, String outDir) {
    return safeOutputPath(outDir, input, fileStemOf(input), outputExt);
  }

  /// Resolves the FFmpeg audio codec name (fixes WAV 16/24/32-bit selection).
  String get ffmpegAudioCodecName {
    if (codec == AudioCodec.wav) {
      return switch (bitDepth) {
        24 => 'pcm_s24le',
        32 => 'pcm_s32le',
        _ => 'pcm_s16le',
      };
    }
    if (codec == AudioCodec.aac && aacBackend == AacBackend.audioToolbox) {
      return 'aac_at';
    }
    return codec.ffmpegName;
  }

  /// Builds FFmpeg arguments for direct FFmpeg audio conversion.
  List<String> buildFfmpegArgs(String input, String outDir) {
    final args = <String>['-hide_banner', '-y', '-i', input];
    if (copyMetadata) {
      args.addAll(['-map_metadata', '0']);
    } else {
      args.addAll(['-map_metadata', '-1']);
    }
    args.addAll(['-map', '0:a?']);
    // Only preserve cover art when source is audio (avoid copying full video track).
    if (codec.supportsCoverArt && !isVideoExtension(input)) {
      args.addAll(['-map', '0:v?', '-c:v', 'copy']);
    }
    args.addAll(['-c:a', ffmpegAudioCodecName]);

    if (sampleRate != 'keep' && sampleRate != 'auto') {
      args.addAll(['-ar', sampleRate]);
    }

    if (codec.isLossless) {
      final fmt = _sampleFmtFor(codec);
      if (fmt.isNotEmpty) args.addAll(['-sample_fmt', fmt]);
      if (codec == AudioCodec.flac) {
        args.addAll(['-compression_level', '$flacCompression']);
      }
    } else {
      switch (codec) {
        case AudioCodec.aac:
          if (aacBackend == AacBackend.audioToolbox) {
            if (bitrateMode == AudioBitrateMode.vbr) {
              args.addAll([
                '-q:a',
                vbrQuality.round().clamp(0, 14).toString(),
              ]);
            } else {
              args.addAll(['-b:a', '${bitrate}k']);
            }
          } else if (bitrateMode == AudioBitrateMode.vbr) {
            args.addAll([
              '-q:a',
              vbrQuality.clamp(0.1, 2.0).toStringAsFixed(1),
            ]);
          } else {
            args.addAll(['-b:a', '${bitrate}k']);
          }
        case AudioCodec.mp3:
          switch (bitrateMode) {
            case AudioBitrateMode.cbr:
              args.addAll(['-b:a', '${bitrate}k']);
            case AudioBitrateMode.abr:
              args.addAll(['-b:a', '${bitrate}k', '-abr', '1']);
            case AudioBitrateMode.vbr:
              args.addAll(['-q:a', vbrQuality.round().clamp(0, 9).toString()]);
          }
        case AudioCodec.opus:
          args.addAll(['-b:a', '${bitrate}k']);
          args.addAll([
            '-vbr',
            bitrateMode == AudioBitrateMode.cbr ? 'off' : 'on',
          ]);
        case AudioCodec.vorbis:
          if (bitrateMode == AudioBitrateMode.vbr) {
            args.addAll(['-q:a', vbrQuality.round().clamp(0, 10).toString()]);
          } else {
            args.addAll(['-b:a', '${bitrate}k']);
          }
        case AudioCodec.flac:
        case AudioCodec.alac:
        case AudioCodec.wav:
          break;
      }
    }

    args.addAll(splitExtraArgs(extraArgs));
    args.add(outputPathFor(input, outDir));
    return args;
  }

  /// Builds qaac64.exe arguments. When [fromPipe] is true, reads WAV PCM from stdin (`-`).
  List<String> buildQaacArgs(
    String input,
    String outDir, {
    bool fromPipe = false,
  }) {
    final args = <String>[];
    switch (qaacMode) {
      case QaacMode.tvbr:
        args.addAll(['-V', '${qaacQuality.clamp(0, 127)}']);
      case QaacMode.cvbr:
        args.addAll(['-v', '$qaacBitrate']);
      case QaacMode.cbr:
        args.addAll(['-c', '$qaacBitrate']);
      case QaacMode.abr:
        args.addAll(['-a', '$qaacBitrate']);
      case QaacMode.he:
        args.addAll(['--he', '-v', '$qaacBitrate']);
    }
    if (sampleRate.isNotEmpty && sampleRate != 'keep') {
      args.addAll(['--rate', sampleRate]);
    }
    if (qaacLowpass > 0) {
      args.addAll(['--lowpass', '$qaacLowpass']);
    }
    if (qaacGain != 0) {
      args.addAll(['--gain', qaacGain.toStringAsFixed(2)]);
    }
    if (qaacNormalize) args.add('-N');
    if (qaacLimiter) args.add('--limiter');
    if (qaacDrc.trim().isNotEmpty) {
      args.addAll(['--drc', qaacDrc.trim()]);
    }
    if (qaacCopyArtwork && !fromPipe) args.add('--copy-artwork');
    if (!qaacSmartPadding) args.add('--no-smart-padding');
    if (qaacThreading) args.add('--threading');
    if (qaacNice) args.add('-n');
    if (qaacVerbose) args.add('--verbose');
    if (fromPipe) {
      args.add('--ignorelength');
    }
    args.addAll(splitExtraArgs(extraArgs));
    args.addAll(['-o', outputPathFor(input, outDir)]);
    args.add(fromPipe ? '-' : input);
    return args;
  }

  /// Builds upstream FFmpeg arguments to decode any audio/video file to WAV PCM on stdout.
  List<String> buildFfmpegToQaacPipeArgs(String input) {
    final args = <String>[
      '-hide_banner',
      '-loglevel',
      'error',
      '-i',
      input,
      '-vn',
      '-map',
      '0:a:0',
      '-c:a',
      'pcm_s24le',
      '-f',
      'wav',
      'pipe:1',
    ];
    return args;
  }

  /// Note: WAV sets bit depth via `-c:a pcm_s16le/pcm_s24le/pcm_s32le`, not `-sample_fmt`.
  String _sampleFmtFor(AudioCodec c) {
    switch (c) {
      case AudioCodec.alac:
        return bitDepth >= 24 ? 's32p' : 's16p';
      case AudioCodec.flac:
        return bitDepth >= 24 ? 's32' : 's16';
      default:
        return '';
    }
  }

  factory AudioSettings.fromJson(Map<String, dynamic> json) {
    final defaultBackend =
        Platform.isWindows ? AacBackend.ffmpeg : AacBackend.ffmpeg;
    return AudioSettings(
      codec: AudioCodec.values.asNameMap()[json['codec']] ?? AudioCodec.aac,
      sampleRate: json['sampleRate'] as String? ?? 'keep',
      copyMetadata: json['copyMetadata'] as bool? ?? true,
      bitDepth: (json['bitDepth'] as num?)?.toInt() ?? 16,
      flacCompression: (json['flacCompression'] as num?)?.toInt() ?? 5,
      bitrateMode: AudioBitrateMode.values.asNameMap()[json['bitrateMode']] ??
          AudioBitrateMode.cbr,
      bitrate: (json['bitrate'] as num?)?.toInt() ?? 192,
      vbrQuality: (json['vbrQuality'] as num?)?.toDouble() ?? 5,
      aacBackend: AacBackend.values.asNameMap()[json['aacBackend']] ??
          defaultBackend,
      qaacMode:
          QaacMode.values.asNameMap()[json['qaacMode']] ?? QaacMode.tvbr,
      qaacQuality: (json['qaacQuality'] as num?)?.toInt() ?? 91,
      qaacBitrate: (json['qaacBitrate'] as num?)?.toInt() ?? 192,
      qaacLowpass: (json['qaacLowpass'] as num?)?.toInt() ?? 0,
      qaacGain: (json['qaacGain'] as num?)?.toDouble() ?? 0,
      qaacNormalize: json['qaacNormalize'] as bool? ?? false,
      qaacLimiter: json['qaacLimiter'] as bool? ?? false,
      qaacDrc: json['qaacDrc'] as String? ?? '',
      qaacCopyArtwork: json['qaacCopyArtwork'] as bool? ?? true,
      qaacSmartPadding: json['qaacSmartPadding'] as bool? ?? true,
      qaacThreading: json['qaacThreading'] as bool? ?? true,
      qaacNice: json['qaacNice'] as bool? ?? false,
      qaacVerbose: json['qaacVerbose'] as bool? ?? false,
      extraArgs: json['extraArgs'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'codec': codec.name,
        'sampleRate': sampleRate,
        'copyMetadata': copyMetadata,
        'bitDepth': bitDepth,
        'flacCompression': flacCompression,
        'bitrateMode': bitrateMode.name,
        'bitrate': bitrate,
        'vbrQuality': vbrQuality,
        'aacBackend': aacBackend.name,
        'qaacMode': qaacMode.name,
        'qaacQuality': qaacQuality,
        'qaacBitrate': qaacBitrate,
        'qaacLowpass': qaacLowpass,
        'qaacGain': qaacGain,
        'qaacNormalize': qaacNormalize,
        'qaacLimiter': qaacLimiter,
        'qaacDrc': qaacDrc,
        'qaacCopyArtwork': qaacCopyArtwork,
        'qaacSmartPadding': qaacSmartPadding,
        'qaacThreading': qaacThreading,
        'qaacNice': qaacNice,
        'qaacVerbose': qaacVerbose,
        'extraArgs': extraArgs,
      };

  String encode() => jsonEncode(toJson());

  static AudioSettings decode(String raw) {
    try {
      return AudioSettings.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return AudioSettings();
    }
  }
}
