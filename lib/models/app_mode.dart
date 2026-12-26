import 'dart:io';

/// Core workspace modes.
enum AppMode { audio, video, mux, concat }

const audioExtensions = {
  'flac', 'wav', 'aac', 'm4a', 'mp3', 'ogg', 'opus', 'wma', 'ape',
  'aiff', 'aif', 'caf', 'alac', 'mp2', 'ac3', 'dts', 'amr', 'au', 'wv',
  'mka', 'dsf', 'dff',
};

const videoExtensions = {
  'mp4', 'mkv', 'mov', 'avi', 'webm', 'flv', 'ts', 'm4v', 'wmv',
  'mpg', 'mpeg', 'm2ts', '3gp', 'rmvb', 'vob', 'ogv', 'mts',
};

const subtitleExtensions = {
  'srt', 'ass', 'ssa', 'vtt', 'sup', 'sub', 'idx',
};

/// Formats that qaac64.exe can decode reliably without an FFmpeg WAV pipe.
/// Note: `.m4a` / `.alac` are intentionally routed through the FFmpeg pipe because
/// real-world Apple Music / iTunes MP4 atoms can crash qaac64's built-in reader (0xC0000005).
const qaacNativeExtensions = {
  'flac', 'wav', 'aif', 'aiff', 'caf',
};

String extensionOf(String path) {
  final dot = path.lastIndexOf('.');
  return dot < 0 ? '' : path.substring(dot + 1).toLowerCase();
}

bool isVideoExtension(String path) => videoExtensions.contains(extensionOf(path));

bool isAudioExtension(String path) => audioExtensions.contains(extensionOf(path));

bool isSubtitleExtension(String path) =>
    subtitleExtensions.contains(extensionOf(path));

bool isQaacNativeExtension(String path) =>
    qaacNativeExtensions.contains(extensionOf(path));

String fileNameOf(String path) => path.split(RegExp(r'[\\/]')).last;

String fileStemOf(String path) {
  final name = fileNameOf(path);
  final dot = name.lastIndexOf('.');
  return dot > 0 ? name.substring(0, dot) : name;
}

/// Builds output path; appends `_out` if it would overwrite the source file.
String safeOutputPath(String outDir, String input, String stem, String ext) {
  var path = '$outDir${Platform.pathSeparator}$stem.$ext';
  if (_normPath(path) == _normPath(input)) {
    path = '$outDir${Platform.pathSeparator}${stem}_out.$ext';
  }
  return path;
}

String _normPath(String p) => p.replaceAll('\\', '/').toLowerCase();

/// Splits a raw CLI extra-args string respecting single and double quotes.
List<String> splitExtraArgs(String raw) {
  final trimmed = raw.trim();
  if (trimmed.isEmpty) return const [];
  final out = <String>[];
  final buf = StringBuffer();
  String? quote;
  for (var i = 0; i < trimmed.length; i++) {
    final ch = trimmed[i];
    if (quote != null) {
      if (ch == quote) {
        quote = null;
      } else {
        buf.write(ch);
      }
    } else if (ch == '"' || ch == "'") {
      quote = ch;
    } else if (ch == ' ' || ch == '\t' || ch == '\r' || ch == '\n') {
      if (buf.isNotEmpty) {
        out.add(buf.toString());
        buf.clear();
      }
    } else {
      buf.write(ch);
    }
  }
  if (buf.isNotEmpty) out.add(buf.toString());
  return out;
}

/// Formats a command argument list into a readable command line string.
String formatCommandLine(String exe, List<String> args) {
  final quoted = args.map((a) {
    if (a.isEmpty) return '""';
    if (RegExp(r'[\s"&|<>^()]').hasMatch(a)) {
      return '"${a.replaceAll('"', r'\"')}"';
    }
    return a;
  });
  return '$exe ${quoted.join(' ')}';
}
