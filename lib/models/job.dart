import 'app_mode.dart';

enum JobEngine { ffmpeg, qaac, ffmpegToQaac }

class Job {
  const Job({
    required this.label,
    required this.input,
    required this.outputPath,
    required this.engine,
    required this.args,
    this.pipeArgs = const [],
    this.fallbackPipeArgs = const [],
    this.fallbackQaacPipeArgs = const [],
    this.copyPipeMetadata = false,
    this.copyPipeArtwork = false,
    this.expectedDurationSec,
  });

  final String label;
  final String input;
  final String outputPath;
  final JobEngine engine;

  /// Primary process args (ffmpeg for [JobEngine.ffmpeg] / [JobEngine.ffmpegToQaac],
  /// or qaac64 for [JobEngine.qaac]).
  final List<String> args;

  /// Secondary downstream process args (qaac64) when [engine] is [JobEngine.ffmpegToQaac].
  final List<String> pipeArgs;

  /// Optional FFmpeg -> WAV pipe fallback args if direct [JobEngine.qaac] fails.
  final List<String> fallbackPipeArgs;
  final List<String> fallbackQaacPipeArgs;

  /// When running via [JobEngine.ffmpegToQaac], remux metadata/artwork from [input]
  /// into [outputPath] after qaac finishes encoding.
  final bool copyPipeMetadata;
  final bool copyPipeArtwork;

  /// Optional total expected duration (used for concat jobs with multiple inputs).
  final double? expectedDurationSec;

  String get displayCommand {
    return switch (engine) {
      JobEngine.ffmpeg => formatCommandLine('ffmpeg', args),
      JobEngine.qaac => formatCommandLine('qaac64', args),
      JobEngine.ffmpegToQaac =>
        '${formatCommandLine('ffmpeg', args)} | ${formatCommandLine('qaac64', pipeArgs)}',
    };
  }
}
