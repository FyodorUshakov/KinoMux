import 'dart:async';
import 'dart:io';

class EngineNotFound implements Exception {
  EngineNotFound(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Locates ffmpeg across Windows / Linux / macOS and verifies GPU encoders.
class FfmpegManager {
  static String get exeName => Platform.isWindows ? 'ffmpeg.exe' : 'ffmpeg';

  static String exePath(String dir) => '$dir${Platform.pathSeparator}$exeName';

  static final Map<String, Set<String>> _hwCache = {};
  static final Map<String, bool> _aacAtCache = {};

  static String? _exeOf(String dir) {
    final d = exePath(dir);
    return File(d).existsSync() ? dir : null;
  }

  static Future<String?> findInPath() async {
    final candidates = <String>[];
    final path = Platform.environment['PATH'] ?? '';
    for (final dir in path.split(Platform.isWindows ? ';' : ':')) {
      final t = dir.trim();
      if (t.isNotEmpty) candidates.add(t);
    }
    if (Platform.isWindows) {
      candidates.addAll(const [
        r'C:\ffmpeg\bin', r'C:\ffmpeg',
        r'E:\ffmpeg\bin', r'E:\ffmpeg',
        r'F:\ffmpeg\bin', r'F:\ffmpeg',
      ]);
    } else {
      candidates.addAll(const [
        '/usr/bin', '/usr/local/bin', '/opt/homebrew/bin',
        '/opt/ffmpeg/bin', '/usr/local/ffmpeg/bin',
      ]);
    }
    for (final c in candidates) {
      final found = _exeOf(c);
      if (found != null) return found;
    }

    try {
      final r = await Process.run(
        Platform.isWindows ? 'where.exe' : 'which',
        [exeName],
      );
      if (r.exitCode == 0) {
        final line = r.stdout.toString().trim().split('\n').first.trim();
        if (line.isNotEmpty && File(line).existsSync()) {
          return File(line).parent.path;
        }
      }
    } catch (_) {}

    if (!Platform.isWindows) return null;
    for (final root in const [r'E:\', r'F:\', r'C:\']) {
      try {
        final entries = Directory(root).listSync(followLinks: false);
        for (final e in entries) {
          if (e is! Directory) continue;
          final name = e.uri.pathSegments.isNotEmpty
              ? e.uri.pathSegments.last.toLowerCase()
              : '';
          if (!name.contains('ffmpeg')) continue;
          final found = _exeOf(e.path);
          if (found != null) return found;
          final inBin = _exeOf('${e.path}${Platform.pathSeparator}bin');
          if (inBin != null) return inBin;
        }
      } catch (_) {}
    }
    return null;
  }

  static Future<String> resolveEngine({String userDir = ''}) async {
    final user = userDir.trim();
    if (user.isNotEmpty) {
      final found = _exeOf(user);
      if (found != null) return found;
      throw EngineNotFound('$exeName not found in: $user');
    }

    final exeParent = File(Platform.resolvedExecutable).parent.path;
    for (final c in [
      '$exeParent${Platform.pathSeparator}ffmpeg',
      exeParent,
    ]) {
      final found = _exeOf(c);
      if (found != null) return found;
    }

    final inPath = await findInPath();
    if (inPath != null) return inPath;

    throw EngineNotFound('$exeName not found');
  }

  static Future<String> version(String dir) async {
    try {
      final r = await Process.run(
        exePath(dir),
        ['-version'],
        workingDirectory: dir,
      );
      final line = r.stdout.toString().trim().split('\n').first.trim();
      return line.isEmpty ? 'exit=${r.exitCode}' : line;
    } catch (e) {
      return 'error: $e';
    }
  }

  /// Queries compiled hardware encoders, then runs a fast 1-frame nullsrc probe
  /// to filter out encoders whose GPU/driver is not actually present.
  static Future<Set<String>> hardwareEncoders(
    String dir, {
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh && _hwCache.containsKey(dir)) {
      return Set<String>.of(_hwCache[dir]!);
    }

    final compiled = <String>{};
    var hasAacAt = false;
    try {
      final r = await Process.run(
        exePath(dir),
        ['-hide_banner', '-encoders'],
        workingDirectory: dir,
      );
      final text = r.stdout.toString();
      if (text.contains(' aac_at ')) hasAacAt = true;
      for (final line in text.split('\n')) {
        for (final m in RegExp(
          r'\b((?:h264|hevc|av1)_(?:nvenc|qsv|amf|videotoolbox|vaapi))\b',
        ).allMatches(line)) {
          final name = m.group(1);
          if (name != null && name.isNotEmpty) compiled.add(name);
        }
      }
    } catch (_) {}
    _aacAtCache[dir] = hasAacAt;

    if (compiled.isEmpty) {
      _hwCache[dir] = {};
      return {};
    }

    // Probe each candidate concurrently with a tiny 1-frame encode.
    final verified = <String>{};
    await Future.wait(compiled.map((enc) async {
      final ok = await _probeEncoder(dir, enc);
      if (ok) verified.add(enc);
    }));

    _hwCache[dir] = verified;
    return Set<String>.of(verified);
  }

  static bool supportsAacAt(String dir) =>
      Platform.isMacOS && (_aacAtCache[dir] ?? false);

  static Future<bool> _probeEncoder(String dir, String encoder) async {
    final args = <String>[
      '-hide_banner',
      '-loglevel',
      'error',
      '-f',
      'lavfi',
      '-i',
      'color=c=black:s=256x256:d=0.04',
      '-frames:v',
      '1',
      if (encoder.contains('vaapi')) ...[
        '-vaapi_device',
        '/dev/dri/renderD128',
        '-vf',
        'format=nv12,hwupload',
      ] else ...[
        '-pix_fmt',
        'yuv420p',
      ],
      '-c:v',
      encoder,
      '-f',
      'null',
      '-',
    ];
    try {
      final proc = await Process.start(
        exePath(dir),
        args,
        workingDirectory: dir,
        includeParentEnvironment: true,
      );
      final code = await proc.exitCode.timeout(
        const Duration(seconds: 4),
        onTimeout: () {
          proc.kill();
          return -1;
        },
      );
      return code == 0;
    } catch (_) {
      return false;
    }
  }
}
