enum LogKind { normal, error, warning, progress }

LogKind classifyLogLine(String line) {
  final l = line.toLowerCase();
  if (l.contains('error') ||
      l.contains('failed') ||
      l.contains('invalid') ||
      l.contains('decoding error') ||
      l.contains('conversion failed') ||
      l.contains('转换失败') ||
      l.contains('启动失败') ||
      l.contains('失败 (exit')) {
    return LogKind.error;
  }
  if (l.contains('warning') ||
      l.contains('warn:') ||
      l.contains('警告') ||
      l.contains('[warn]')) {
    return LogKind.warning;
  }
  if (l.contains('time=') ||
      l.contains('bitrate=') ||
      l.contains('size=') ||
      l.contains('speed=') ||
      l.contains('fps=') ||
      l.contains('frame=') ||
      l.contains('out_time') ||
      l.contains('progress=') ||
      RegExp(r'\[\d+(?:\.\d+)?%\]').hasMatch(l)) {
    return LogKind.progress;
  }
  return LogKind.normal;
}
