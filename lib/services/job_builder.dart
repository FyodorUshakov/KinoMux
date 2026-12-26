import 'dart:io';

import '../models/app_mode.dart';
import '../models/audio_settings.dart';
import '../models/concat_settings.dart';
import '../models/job.dart';
import '../models/mux_settings.dart';
import '../models/queue_item.dart';
import '../models/video_settings.dart';

/// Builds executable [Job] descriptors for all modes.
class JobBuilder {
  static String _dirFor(String outDir, String input) {
    final d = outDir.trim();
    return d.isEmpty ? File(input).parent.path : d;
  }

  static Job audioJob(AudioSettings s, QueueItem item, String outDir) {
    final dir = _dirFor(outDir, item.path);
    final outPath = s.outputPathFor(item.path, dir);
    if (s.usesQaac) {
      final canCopyArtwork = s.qaacCopyArtwork && !isVideoExtension(item.path);
      if (s.needsQaacPipe(item.path)) {
        return Job(
          label: item.name,
          input: item.path,
          outputPath: outPath,
          engine: JobEngine.ffmpegToQaac,
          args: s.buildFfmpegToQaacPipeArgs(item.path),
          pipeArgs: s.buildQaacArgs(item.path, dir, fromPipe: true),
          copyPipeMetadata: s.copyMetadata,
          copyPipeArtwork: canCopyArtwork,
          expectedDurationSec: item.durationSec,
        );
      }
      return Job(
        label: item.name,
        input: item.path,
        outputPath: outPath,
        engine: JobEngine.qaac,
        args: s.buildQaacArgs(item.path, dir, fromPipe: false),
        fallbackPipeArgs: s.buildFfmpegToQaacPipeArgs(item.path),
        fallbackQaacPipeArgs: s.buildQaacArgs(item.path, dir, fromPipe: true),
        copyPipeMetadata: s.copyMetadata,
        copyPipeArtwork: canCopyArtwork,
        expectedDurationSec: item.durationSec,
      );
    }
    return Job(
      label: item.name,
      input: item.path,
      outputPath: outPath,
      engine: JobEngine.ffmpeg,
      args: s.buildFfmpegArgs(item.path, dir),
      expectedDurationSec: item.durationSec,
    );
  }

  static List<Job> audioJobs(
    AudioSettings s,
    List<QueueItem> items,
    String outDir,
  ) =>
      [for (final item in items) audioJob(s, item, outDir)];

  static Job videoJob(VideoSettings s, QueueItem item, String outDir) {
    final dir = _dirFor(outDir, item.path);
    return Job(
      label: item.name,
      input: item.path,
      outputPath: s.outputPathFor(item.path, dir),
      engine: JobEngine.ffmpeg,
      args: s.buildArgs(item.path, dir),
      expectedDurationSec: item.durationSec,
    );
  }

  static List<Job> videoJobs(
    VideoSettings s,
    List<QueueItem> items,
    String outDir,
  ) =>
      [for (final item in items) videoJob(s, item, outDir)];

  static Job? muxJob(
    MuxSettings s,
    String videoFile,
    List<String> audioFiles,
    List<String> subtitleFiles,
    String outDir,
  ) {
    if (videoFile.isEmpty) return null;
    final dir = _dirFor(outDir, videoFile);
    return Job(
      label: fileNameOf(videoFile),
      input: videoFile,
      outputPath: s.outputPathFor(videoFile, dir),
      engine: JobEngine.ffmpeg,
      args: s.buildArgs(videoFile, audioFiles, subtitleFiles, dir),
    );
  }

  static Job? concatJob(
    ConcatSettings s,
    List<QueueItem> items,
    String outDir, {
    required String listFile,
    (int, int)? targetResolution,
    bool allHaveAudio = true,
  }) {
    if (items.isEmpty) return null;
    final inputs = [for (final i in items) i.path];
    final first = inputs.first;
    final dir = _dirFor(outDir, first);
    final videoSource = isVideoExtension(first);

    double? totalDuration;
    var hasAllDurs = true;
    var sum = 0.0;
    for (final item in items) {
      if (item.durationSec != null && item.durationSec! > 0) {
        sum += item.durationSec!;
      } else {
        hasAllDurs = false;
      }
    }
    if (hasAllDurs && sum > 0) totalDuration = sum;

    return Job(
      label: '${items.length} clips',
      input: first,
      outputPath: s.outputPathFor(inputs, dir),
      engine: JobEngine.ffmpeg,
      args: s.buildArgs(
        inputs,
        dir,
        listFile: listFile,
        videoSource: videoSource,
        targetResolution: targetResolution,
        allHaveAudio: allHaveAudio,
      ),
      expectedDurationSec: totalDuration,
    );
  }

  /// Formats a single concat demuxer line with proper single-quote escaping.
  static String formatConcatListLine(String path) {
    final normalized = path.replaceAll('\\', '/').replaceAll("'", r"'\''");
    return "file '$normalized'";
  }

  static Future<String> writeConcatList(List<String> paths) async {
    final dir = Directory.systemTemp.createTempSync('kinomux_concat_');
    final listFile = File('${dir.path}${Platform.pathSeparator}list.txt');
    final buf = StringBuffer();
    for (final p in paths) {
      buf.writeln(formatConcatListLine(p));
    }
    await listFile.writeAsString(buf.toString());
    return listFile.path;
  }
}
