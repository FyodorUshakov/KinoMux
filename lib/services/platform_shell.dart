import 'dart:io';

/// Reveals a file or opens a folder in the OS file manager.
class PlatformShell {
  static Future<void> revealFile(String path) async {
    final f = File(path);
    final targetExists = f.existsSync();
    final dirPath = targetExists ? f.parent.path : path;
    try {
      if (Platform.isWindows) {
        if (targetExists) {
          await Process.start('explorer.exe', ['/select,', path]);
        } else if (Directory(dirPath).existsSync()) {
          await Process.start('explorer.exe', [dirPath]);
        }
      } else if (Platform.isMacOS) {
        if (targetExists) {
          await Process.start('open', ['-R', path]);
        } else if (Directory(dirPath).existsSync()) {
          await Process.start('open', [dirPath]);
        }
      } else if (Platform.isLinux) {
        if (Directory(dirPath).existsSync()) {
          await Process.start('xdg-open', [dirPath]);
        }
      }
    } catch (_) {}
  }
}
