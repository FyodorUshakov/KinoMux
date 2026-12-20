import 'dart:io';

import 'ffmpeg_manager.dart';

/// Locates and validates qaac64.exe (Apple CoreAudio AAC encoder) on Windows.
class QaacManager {
  static bool get supported => Platform.isWindows;

  static const exeName = 'qaac64.exe';

  static String exePath(String dir) => '$dir${Platform.pathSeparator}$exeName';

  static String? _exeOf(String dir) {
    final f = File(exePath(dir));
    return f.existsSync() ? dir : null;
  }

  /// Search order: manual dir -> app/qaac -> PATH -> %LOCALAPPDATA%\qaac_engine -> E:\qaac -> C:\qaac.
  static Future<String> resolveEngine({String userDir = ''}) async {
    if (!supported) {
      throw EngineNotFound('qaac is only supported on Windows');
    }

    final user = userDir.trim();
    if (user.isNotEmpty) {
      final found = _exeOf(user);
      if (found != null) return found;
      throw EngineNotFound('$exeName not found in: $user');
    }

    final candidates = <String>[];
    final exeParent = File(Platform.resolvedExecutable).parent.path;
    candidates.add('$exeParent${Platform.pathSeparator}qaac');
    candidates.add(exeParent);

    final path = Platform.environment['PATH'] ?? '';
    for (final dir in path.split(';')) {
      final t = dir.trim();
      if (t.isNotEmpty) candidates.add(t);
    }

    final local = Platform.environment['LOCALAPPDATA'];
    if (local != null && local.isNotEmpty) {
      candidates.add('$local${Platform.pathSeparator}qaac_engine');
    }
    candidates.addAll(const [r'E:\qaac', r'C:\qaac', r'F:\qaac']);

    for (final c in candidates) {
      final found = _exeOf(c);
      if (found != null) return found;
    }

    throw EngineNotFound('$exeName not found');
  }

  /// Runs `qaac64.exe --check` to verify qaac and CoreAudioToolbox availability.
  static Future<({bool ok, String status})> check(String dir) async {
    try {
      final result = await Process.run(
        exePath(dir),
        ['--check'],
        workingDirectory: dir,
      );
      final out = result.stdout.toString().trim();
      final err = result.stderr.toString().trim();
      final text = [if (out.isNotEmpty) out, if (err.isNotEmpty) err]
          .join('\n')
          .trim();
      final firstLine = text.isEmpty ? 'exit=${result.exitCode}' : text.split('\n').first.trim();
      final ok = result.exitCode == 0 && !text.toLowerCase().contains('not available');
      return (ok: ok, status: firstLine);
    } catch (e) {
      return (ok: false, status: 'error: $e');
    }
  }
}
