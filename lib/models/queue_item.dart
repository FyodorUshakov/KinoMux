import 'package:flutter/foundation.dart';

import 'app_mode.dart';

enum FileStatus { queued, running, done, failed, cancelled }

class QueueItem {
  QueueItem(this.path);

  final String path;
  final ValueNotifier<int> revision = ValueNotifier<int>(0);
  FileStatus status = FileStatus.queued;
  String detail = '';
  double progress = 0; // 0.0 - 1.0
  String outputPath = '';
  bool hasWarning = false;

  void markChanged() => revision.value++;

  // Probed metadata
  String format = '';
  double? sizeMb;
  double? durationSec;
  int? bitrateKbps;
  String? audioCodec;
  String? videoCodec;
  String? resolution;
  int? width;
  int? height;
  String? bitDepthLabel;
  String? sampleRate;
  String? channels;
  bool hasAudio = true;
  bool hasVideo = false;

  String get name => fileNameOf(path);

  bool get isVideo => hasVideo || isVideoExtension(path);

  String get metaSummary {
    final parts = <String>[];
    if (format.isNotEmpty) parts.add(format.toUpperCase());
    if (videoCodec != null && videoCodec!.isNotEmpty) {
      parts.add(videoCodec!.toUpperCase());
    }
    if (resolution != null && resolution!.isNotEmpty) {
      parts.add(resolution!);
    }
    if (bitDepthLabel != null && bitDepthLabel!.isNotEmpty) {
      parts.add(bitDepthLabel!);
    }
    if (sampleRate != null && sampleRate!.isNotEmpty && videoCodec == null) {
      final hz = int.tryParse(sampleRate!);
      if (hz != null) {
        final khz = hz / 1000;
        parts.add(
          khz == khz.roundToDouble()
              ? '${khz.round()} kHz'
              : '${khz.toStringAsFixed(1)} kHz',
        );
      }
    }
    if (sizeMb != null) {
      parts.add(
        sizeMb! >= 1024
            ? '${(sizeMb! / 1024).toStringAsFixed(2)} GB'
            : sizeMb! >= 10
                ? '${sizeMb!.toStringAsFixed(1)} MB'
                : '${sizeMb!.toStringAsFixed(2)} MB',
      );
    }
    if (durationSec != null && durationSec! > 0) {
      parts.add(formatDuration(durationSec!));
    }
    if (bitrateKbps != null && bitrateKbps! > 0 && videoCodec == null) {
      parts.add('$bitrateKbps kbps');
    }
    return parts.join(' · ');
  }

  static String formatDuration(double sec) {
    final total = sec.round();
    final h = total ~/ 3600;
    final m = (total % 3600) ~/ 60;
    final s = total % 60;
    final mm = m.toString().padLeft(2, '0');
    final ss = s.toString().padLeft(2, '0');
    return h > 0 ? '$h:$mm:$ss' : '$mm:$ss';
  }
}
