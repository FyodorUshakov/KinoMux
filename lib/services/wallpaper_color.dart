import 'dart:async';
import 'dart:ffi';
import 'dart:io';
import 'dart:typed_data';

import 'package:ffi/ffi.dart';
import 'package:flutter/material.dart' show Color;
import 'package:win32/win32.dart';

import 'ffmpeg_manager.dart';

class WallpaperColor {
  static bool get supported => Platform.isWindows;

  static String? _wallpaperPath() {
    if (!supported) return null;
    final buf = calloc<Uint16>(260);
    try {
      final ok = SystemParametersInfo(SPI_GETDESKWALLPAPER, 260, buf, 0);
      if (ok == 0) return null;
      final chars = buf.asTypedList(260);
      final end = chars.indexOf(0);
      final path = String.fromCharCodes(end < 0 ? chars : chars.take(end));
      return path.isEmpty ? null : path;
    } catch (_) {
      return null;
    } finally {
      calloc.free(buf);
    }
  }

  static Future<Color?> _dominantColor(String ffmpegDir, String path) async {
    try {
      final proc = await Process.start(
        FfmpegManager.exePath(ffmpegDir),
        [
          '-hide_banner', '-loglevel', 'error', '-y',
          '-i', path,
          '-vf', 'scale=8:8',
          '-frames:v', '1',
          '-f', 'rawvideo', '-pix_fmt', 'rgb24', '-',
        ],
        workingDirectory: ffmpegDir,
        includeParentEnvironment: true,
      );
      final builder = BytesBuilder();
      final sub = proc.stdout.listen(builder.add);
      final code = await proc.exitCode.timeout(
        const Duration(seconds: 25),
        onTimeout: () {
          proc.kill();
          return -1;
        },
      );
      await sub.cancel();
      if (code != 0) return null;
      final bytes = builder.takeBytes();
      if (bytes.length < 3) return null;
      return _dominantFromRgb24(bytes);
    } catch (_) {
      return null;
    }
  }

  static Color _dominantFromRgb24(Uint8List bytes) {
    final counts = <int, List<int>>{};
    var sumR = 0, sumG = 0, sumB = 0;
    final n = bytes.length ~/ 3;
    for (var i = 0; i + 2 < bytes.length; i += 3) {
      final r = bytes[i], g = bytes[i + 1], b = bytes[i + 2];
      sumR += r;
      sumG += g;
      sumB += b;
      final key = (r >> 5) << 10 | (g >> 5) << 5 | (b >> 5);
      counts.putIfAbsent(key, () => [0, 0, 0, 0]);
      final c = counts[key]!;
      c[0]++;
      c[1] += r;
      c[2] += g;
      c[3] += b;
    }
    if (counts.isEmpty) return const Color(0xFF4C9AFF);
    List<int>? best;
    for (final c in counts.values) {
      if (best == null || c[0] > best[0]) best = c;
    }
    if (best != null && best[0] >= 2) {
      return Color(0xFF000000 |
          ((best[1] ~/ best[0]) << 16) |
          ((best[2] ~/ best[0]) << 8) |
          (best[3] ~/ best[0]));
    }
    return Color(0xFF000000 |
        ((sumR ~/ n) << 16) |
        ((sumG ~/ n) << 8) |
        (sumB ~/ n));
  }

  static Color? _accentColor() {
    if (!supported) return null;
    final p = calloc<Uint32>(1);
    final o = calloc<Int32>(1);
    try {
      final hr = DwmGetColorizationColor(p, o);
      if (hr != 0) return null;
      return Color(0xFF000000 | (p.value & 0xFFFFFF));
    } catch (_) {
      return null;
    } finally {
      calloc.free(p);
      calloc.free(o);
    }
  }

  static Future<Color?> extract({String ffmpegDir = ''}) async {
    if (!supported) return null;
    final path = _wallpaperPath();
    if (path != null && ffmpegDir.isNotEmpty) {
      final c = await _dominantColor(ffmpegDir, path);
      if (c != null) return c;
    }
    return _accentColor();
  }
}
