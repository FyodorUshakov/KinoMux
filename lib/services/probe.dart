import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'ffmpeg_manager.dart';

class MediaInfo {
  final double? durationSec;
  final int? bitrateKbps;
  final String? audioCodec;
  final String? sampleRate;
  final String? channels;
  final String? videoCodec;
  final String? resolution;
  final int? width;
  final int? height;
  final String? sampleFormat;
  final int? bitDepth;
  final String? bitDepthLabel;
  final bool hasAudio;
  final bool hasVideo;

  const MediaInfo({
    this.durationSec,
    this.bitrateKbps,
    this.audioCodec,
    this.sampleRate,
    this.channels,
    this.videoCodec,
    this.resolution,
    this.width,
    this.height,
    this.sampleFormat,
    this.bitDepth,
    this.bitDepthLabel,
    this.hasAudio = false,
    this.hasVideo = false,
  });

  /// Parses media metadata from `ffmpeg -hide_banner -i <file>` stderr output.
  factory MediaInfo.parse(String text) {
    double? duration;
    int? bitrate;
    String? audioCodec;
    String? sampleRate;
    String? channels;
    String? sampleFormat;
    int? bitDepth;
    String? bitDepthLabel;
    int? annotatedBits;
    String? videoCodec;
    String? resolution;
    int? width;
    int? height;

    final dur = RegExp(r'Duration:\s*(\d+):(\d+):(\d+(?:\.\d+)?)')
        .firstMatch(text);
    if (dur != null) {
      duration = int.parse(dur.group(1)!) * 3600 +
          int.parse(dur.group(2)!) * 60 +
          double.parse(dur.group(3)!);
    }
    final br = RegExp(r'bitrate:\s*(\d+(?:\.\d+)?)\s*kb/s').firstMatch(text);
    if (br != null) bitrate = double.parse(br.group(1)!).round();

    final audio = RegExp(
      r'Stream #\d+:\d+.*?Audio:\s*([^,\s]+)(?:\s*\([^)]*\))?,\s*(\d+)\s*Hz,\s*([^,\s]+)(?:,\s*([^,\s]+))?(?:\s*\((\d+)\s+bit\))?',
    ).firstMatch(text);
    if (audio != null) {
      audioCodec = audio.group(1);
      sampleRate = audio.group(2);
      channels = audio.group(3);
      sampleFormat = audio.group(4);
      annotatedBits = int.tryParse(audio.group(5) ?? '');
    }

    final codec = audioCodec ?? '';
    final isLossless = codec.contains('pcm') ||
        const {
          'flac', 'alac', 'ape', 'wv', 'tta', 'wavpack',
          'mlp', 'truehd', 'aiff',
        }.contains(codec);
    if (isLossless) {
      final raw =
          RegExp(r'bits_per_raw_sample=(\d+)').firstMatch(text)?.group(1);
      final rawDepth = raw == null ? null : int.tryParse(raw);
      bitDepth = annotatedBits ?? rawDepth ?? _sampleFmtDepth(sampleFormat);
      bitDepthLabel = _depthLabel(bitDepth, sampleFormat);
    }

    // Anchor video codec & resolution to non-attached_pic Video stream lines.
    for (final line in text.split('\n')) {
      if (!line.contains('Video:')) continue;
      if (line.toLowerCase().contains('attached pic')) continue;
      final vm = RegExp(r'Stream #\d+:\d+.*?Video:\s*([^,\s]+)').firstMatch(line);
      if (vm == null) continue;
      videoCodec = vm.group(1);
      final res = RegExp(r',\s*(\d{2,5})x(\d{2,5})(?:\s|\[|,|$)').firstMatch(line);
      if (res != null) {
        width = int.parse(res.group(1)!);
        height = int.parse(res.group(2)!);
        resolution = '$width×$height';
      }
      break;
    }

    return MediaInfo(
      durationSec: duration,
      bitrateKbps: bitrate,
      audioCodec: audioCodec,
      sampleRate: sampleRate,
      channels: channels,
      videoCodec: videoCodec,
      resolution: resolution,
      width: width,
      height: height,
      sampleFormat: sampleFormat,
      bitDepth: bitDepth,
      bitDepthLabel: bitDepthLabel,
      hasAudio: audioCodec != null,
      hasVideo: videoCodec != null,
    );
  }
}

int? _sampleFmtDepth(String? fmt) {
  switch (fmt) {
    case 's16':
    case 's16p':
      return 16;
    case 's24':
      return 24;
    case 's32':
    case 's32p':
      return 32;
    case 'flt':
    case 'fltp':
      return 32;
    case 'dbl':
    case 'dblp':
      return 64;
  }
  return null;
}

String? _depthLabel(int? depth, String? fmt) {
  if (depth == null) return null;
  if (fmt == 'flt' || fmt == 'fltp') return '32-bit float';
  if (fmt == 'dbl' || fmt == 'dblp') return '64-bit float';
  return '$depth-bit';
}

class _ProbeTask {
  _ProbeTask(this.run, this.completer);

  final Future<MediaInfo?> Function() run;
  final Completer<MediaInfo?> completer;
}

class MediaProbe {
  static const int maxConcurrentProbes = 4;

  static int _activeProbes = 0;
  static final List<_ProbeTask> _pending = [];

  static Future<double?> duration(String ffmpegDir, String input) async {
    final result = await info(ffmpegDir, input);
    return result?.durationSec;
  }

  /// Schedules a bounded-concurrency probe so adding hundreds of files never
  /// spawns hundreds of simultaneous ffmpeg processes.
  static Future<MediaInfo?> scheduleInfo(
    String ffmpegDir,
    String input, {
    bool Function()? isCancelled,
  }) {
    final completer = Completer<MediaInfo?>();
    _pending.add(_ProbeTask(() async {
      if (isCancelled?.call() ?? false) return null;
      return info(ffmpegDir, input);
    }, completer));
    _pump();
    return completer.future;
  }

  static void _pump() {
    while (_activeProbes < maxConcurrentProbes && _pending.isNotEmpty) {
      final task = _pending.removeAt(0);
      _activeProbes++;
      task.run().then((result) {
        if (!task.completer.isCompleted) task.completer.complete(result);
      }).catchError((Object _) {
        if (!task.completer.isCompleted) task.completer.complete(null);
      }).whenComplete(() {
        _activeProbes--;
        _pump();
      });
    }
  }

  static Future<MediaInfo?> info(String ffmpegDir, String input) async {
    try {
      final proc = await Process.start(
        FfmpegManager.exePath(ffmpegDir),
        ['-hide_banner', '-i', input],
        workingDirectory: ffmpegDir,
        includeParentEnvironment: true,
      );
      final err = await proc.stderr
          .transform(const Utf8Decoder(allowMalformed: true))
          .join()
          .timeout(
            const Duration(seconds: 20),
            onTimeout: () {
              proc.kill();
              return '';
            },
          );
      if (err.isEmpty) return null;
      return MediaInfo.parse(err);
    } catch (_) {
      return null;
    }
  }
}
