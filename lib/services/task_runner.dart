import 'dart:async';
import 'dart:convert';
import 'dart:io';

import '../models/audio_settings.dart';
import '../models/job.dart';
import '../models/log_style.dart';
import 'ffmpeg_manager.dart';
import 'probe.dart';
import 'qaac_manager.dart';

/// Identifies trailing FLAC frame decode errors common in NetEase Cloud Music downloads.
bool isFlacFrameDecodeError(String line) {
  final l = line.toLowerCase();
  return l.contains('invalid sync code') ||
      l.contains('invalid frame header') ||
      l.contains('decode_frame() failed') ||
      l.contains('decoding error');
}

/// Parses qaac stderr/stdout progress lines such as `[64.2%] 2:14.1/3:28.5 (48.2x)`.
double? parseQaacProgress(String line) {
  final m = RegExp(r'\[(\d+(?:\.\d+)?)%\]').firstMatch(line);
  if (m == null) return null;
  final pct = double.tryParse(m.group(1)!);
  if (pct == null) return null;
  return (pct / 100.0).clamp(0.0, 1.0);
}

class JobResult {
  const JobResult({
    required this.ok,
    required this.exitCode,
    this.cancelled = false,
    this.hasDecodeWarning = false,
    this.benignTailWatermark = false,
    this.errorText = '',
  });

  final bool ok;
  final int exitCode;
  final bool cancelled;
  final bool hasDecodeWarning;
  final bool benignTailWatermark;
  final String errorText;
}

/// Executes individual FFmpeg, qaac, and piped FFmpeg->qaac jobs.
class TaskRunner {
  TaskRunner({
    required this.ffmpegDir,
    required this.qaacDir,
    required this.onLog,
    required this.onProgress,
    required this.isCancelled,
  });

  final String ffmpegDir;
  final String qaacDir;
  final void Function(String line) onLog;
  final void Function(double progress) onProgress;
  final bool Function() isCancelled;

  final List<Process> _activeProcs = [];

  void killAll() {
    for (final p in List<Process>.of(_activeProcs)) {
      try {
        p.kill();
      } catch (_) {}
    }
  }

  Future<JobResult> run(Job job) async {
    return switch (job.engine) {
      JobEngine.ffmpeg => _runFfmpeg(job),
      JobEngine.qaac => _runQaac(job),
      JobEngine.ffmpegToQaac => _runPipe(job),
    };
  }

  Future<JobResult> _runFfmpeg(Job job) async {
    double? duration = job.expectedDurationSec;
    String? channels;
    if (job.input.isNotEmpty && (duration == null || job.args.contains('libopus'))) {
      final media = await MediaProbe.info(ffmpegDir, job.input);
      duration ??= media?.durationSec;
      channels = media?.channels;
    }

    final runArgs = ['-nostats', '-progress', 'pipe:1', ...job.args];

    // Clamp mono Opus bitrate to libopus 256kbps/ch limit.
    final bIdx = runArgs.indexOf('-b:a');
    if (bIdx >= 0 && bIdx + 1 < runArgs.length && runArgs.contains('libopus')) {
      final kbps = int.tryParse(runArgs[bIdx + 1].replaceAll('k', ''));
      final clamped = kbps == null
          ? null
          : AudioSettings.opusClampForChannels(kbps, channels);
      if (clamped != null) {
        runArgs[bIdx + 1] = '${clamped}k';
        onLog('[warn] Mono source detected; Opus bitrate clamped to ${clamped}k');
      }
    }

    onLog('> ffmpeg ${runArgs.join(' ')}');

    Process proc;
    try {
      proc = await Process.start(
        FfmpegManager.exePath(ffmpegDir),
        runArgs,
        workingDirectory: ffmpegDir,
        includeParentEnvironment: true,
      );
    } catch (e) {
      return JobResult(ok: false, exitCode: -1, errorText: e.toString());
    }

    _activeProcs.add(proc);
    final errorLines = <String>[];
    var sawError = false;

    final outDone = proc.stdout
        .transform(const Utf8Decoder(allowMalformed: true))
        .transform(const LineSplitter())
        .listen((line) {
      final l = line.trim();
      if (l.startsWith('out_time_us=')) {
        final us = int.tryParse(l.substring('out_time_us='.length));
        if (us != null && duration != null && duration > 0) {
          onProgress((us / 1e6 / duration).clamp(0.0, 1.0));
        }
      } else if (l == 'progress=end') {
        onProgress(1.0);
      }
    }, onError: (_) {}).asFuture<void>();

    final errDone = proc.stderr
        .transform(const Utf8Decoder(allowMalformed: true))
        .transform(const LineSplitter())
        .listen((line) {
      final l = line.trim();
      if (l.isNotEmpty && !l.startsWith('frame=') && !l.startsWith('fps=')) {
        if (classifyLogLine(l) == LogKind.error) {
          sawError = true;
          errorLines.add(l);
        }
        onLog('  $l');
      }
    }, onError: (_) {}).asFuture<void>();

    final code = await proc.exitCode;
    await Future.wait([outDone, errDone]);
    _activeProcs.remove(proc);

    if (isCancelled()) {
      _cleanupPartial(job.outputPath);
      return JobResult(ok: false, exitCode: code, cancelled: true);
    }

    final ok = code == 0 && File(job.outputPath).existsSync();
    if (sawError && ok) {
      final benign = await _isBenignTailWatermark(job, duration, errorLines);
      if (benign) {
        return JobResult(ok: true, exitCode: code, benignTailWatermark: true);
      }
      return JobResult(ok: true, exitCode: code, hasDecodeWarning: true);
    }

    return JobResult(
      ok: ok,
      exitCode: code,
      errorText: ok ? '' : 'exit=$code',
    );
  }

  Future<JobResult> _runQaac(Job job) async {
    onLog('> qaac64 ${job.args.join(' ')}');

    Process proc;
    try {
      proc = await Process.start(
        QaacManager.exePath(qaacDir),
        job.args,
        workingDirectory: qaacDir,
        includeParentEnvironment: true,
      );
    } catch (e) {
      return JobResult(ok: false, exitCode: -1, errorText: e.toString());
    }

    _activeProcs.add(proc);
    void handleLine(String raw) {
      for (final part in raw.split('\r')) {
        final l = part.trim();
        if (l.isEmpty) continue;
        final prog = parseQaacProgress(l);
        if (prog != null) {
          onProgress(prog);
        } else {
          onLog('  $l');
        }
      }
    }

    final outDone = proc.stdout
        .transform(const Utf8Decoder(allowMalformed: true))
        .transform(const LineSplitter())
        .listen(handleLine, onError: (_) {})
        .asFuture<void>();
    final errDone = proc.stderr
        .transform(const Utf8Decoder(allowMalformed: true))
        .transform(const LineSplitter())
        .listen(handleLine, onError: (_) {})
        .asFuture<void>();

    final code = await proc.exitCode;
    await Future.wait([outDone, errDone]);
    _activeProcs.remove(proc);

    if (isCancelled()) {
      _cleanupPartial(job.outputPath);
      return JobResult(ok: false, exitCode: code, cancelled: true);
    }

    final ok = code == 0 && File(job.outputPath).existsSync();
    if (ok) {
      onProgress(1.0);
      return JobResult(ok: true, exitCode: code);
    }

    // Automatic fallback: if direct qaac decode failed (e.g., 0xC0000005 on quirky tags/atoms)
    // and FFmpeg is available, retry cleanly via FFmpeg -> WAV pipe -> qaac.
    if (ffmpegDir.isNotEmpty &&
        job.fallbackPipeArgs.isNotEmpty &&
        job.fallbackQaacPipeArgs.isNotEmpty) {
      _cleanupPartial(job.outputPath);
      onLog(
        '[warn] qaac direct decode failed (exit=$code); retrying via FFmpeg WAV pipe...',
      );
      final pipeJob = Job(
        label: job.label,
        input: job.input,
        outputPath: job.outputPath,
        engine: JobEngine.ffmpegToQaac,
        args: job.fallbackPipeArgs,
        pipeArgs: job.fallbackQaacPipeArgs,
        copyPipeMetadata: job.copyPipeMetadata,
        copyPipeArtwork: job.copyPipeArtwork,
        expectedDurationSec: job.expectedDurationSec,
      );
      return _runPipe(pipeJob);
    }

    return JobResult(ok: false, exitCode: code, errorText: 'exit=$code');
  }

  Future<JobResult> _runPipe(Job job) async {
    double? duration = job.expectedDurationSec;
    if (duration == null && job.input.isNotEmpty) {
      duration = await MediaProbe.duration(ffmpegDir, job.input);
    }

    onLog('> ${job.displayCommand}');

    final needsPostRemux =
        (job.copyPipeMetadata || job.copyPipeArtwork) && job.input.isNotEmpty;
    final tempOutPath = needsPostRemux
        ? '${job.outputPath}.kinomux_tmp.m4a'
        : job.outputPath;
    final effectiveQaacArgs = List<String>.of(job.pipeArgs);
    if (needsPostRemux) {
      final outIdx = effectiveQaacArgs.indexOf('-o');
      if (outIdx >= 0 && outIdx + 1 < effectiveQaacArgs.length) {
        effectiveQaacArgs[outIdx + 1] = tempOutPath;
      }
    }

    Process? ffProc;
    Process qaacProc;
    try {
      ffProc = await Process.start(
        FfmpegManager.exePath(ffmpegDir),
        job.args,
        workingDirectory: ffmpegDir,
        includeParentEnvironment: true,
      );
      qaacProc = await Process.start(
        QaacManager.exePath(qaacDir),
        effectiveQaacArgs,
        workingDirectory: qaacDir,
        includeParentEnvironment: true,
      );
    } catch (e) {
      if (ffProc != null) {
        try {
          ffProc.kill();
        } catch (_) {}
      }
      return JobResult(ok: false, exitCode: -1, errorText: e.toString());
    }

    _activeProcs.addAll([ffProc, qaacProc]);

    // Pipe FFmpeg stdout (WAV PCM) directly into qaac stdin.
    final pipeFuture = ffProc.stdout.pipe(qaacProc.stdin).catchError((_) {});

    final ffErrDone = ffProc.stderr
        .transform(const Utf8Decoder(allowMalformed: true))
        .transform(const LineSplitter())
        .listen((l) {
      if (l.trim().isNotEmpty) onLog('  [ffmpeg] ${l.trim()}');
    }, onError: (_) {}).asFuture<void>();

    void handleQaacLine(String raw) {
      for (final part in raw.split('\r')) {
        final l = part.trim();
        if (l.isEmpty) continue;
        final prog = parseQaacProgress(l);
        if (prog != null) {
          onProgress(prog);
        } else if (duration != null && duration > 0) {
          // qaac piped mode prints encoded seconds like "1:23.4 (42.1x)"
          final tm = RegExp(r'(?:(\d+):)?(\d+):(\d+(?:\.\d+)?)').firstMatch(l);
          if (tm != null && l.contains('x)')) {
            final h = int.tryParse(tm.group(1) ?? '0') ?? 0;
            final m = int.parse(tm.group(2)!);
            final s = double.parse(tm.group(3)!);
            onProgress(((h * 3600 + m * 60 + s) / duration).clamp(0.0, 0.99));
          } else {
            onLog('  [qaac] $l');
          }
        } else {
          onLog('  [qaac] $l');
        }
      }
    }

    final qOutDone = qaacProc.stdout
        .transform(const Utf8Decoder(allowMalformed: true))
        .transform(const LineSplitter())
        .listen(handleQaacLine, onError: (_) {})
        .asFuture<void>();
    final qErrDone = qaacProc.stderr
        .transform(const Utf8Decoder(allowMalformed: true))
        .transform(const LineSplitter())
        .listen(handleQaacLine, onError: (_) {})
        .asFuture<void>();

    final codes = await Future.wait([ffProc.exitCode, qaacProc.exitCode]);
    await Future.wait([pipeFuture, ffErrDone, qOutDone, qErrDone]);
    _activeProcs.remove(ffProc);
    _activeProcs.remove(qaacProc);

    if (isCancelled()) {
      _cleanupPartial(tempOutPath);
      _cleanupPartial(job.outputPath);
      return JobResult(ok: false, exitCode: codes[1], cancelled: true);
    }

    final pipeOk =
        codes[0] == 0 && codes[1] == 0 && File(tempOutPath).existsSync();
    if (!pipeOk) {
      _cleanupPartial(tempOutPath);
      return JobResult(
        ok: false,
        exitCode: codes[1] != 0 ? codes[1] : codes[0],
        errorText: 'ffmpeg=${codes[0]}, qaac=${codes[1]}',
      );
    }

    if (needsPostRemux) {
      final remuxed = await _remuxPipeMetadata(
        encodedTmp: tempOutPath,
        originalInput: job.input,
        finalOutput: job.outputPath,
        copyMetadata: job.copyPipeMetadata,
        copyArtwork: job.copyPipeArtwork,
      );
      if (remuxed) {
        _cleanupPartial(tempOutPath);
      } else {
        // Remux failed (e.g. unsupported cover format): keep the valid qaac audio output.
        onLog('[warn] Metadata/artwork remux skipped; keeping encoded audio');
        try {
          if (File(job.outputPath).existsSync()) {
            File(job.outputPath).deleteSync();
          }
          File(tempOutPath).renameSync(job.outputPath);
        } catch (_) {
          _cleanupPartial(tempOutPath);
        }
      }
    }

    final ok = File(job.outputPath).existsSync();
    if (ok) onProgress(1.0);
    return JobResult(
      ok: ok,
      exitCode: ok ? 0 : -1,
      errorText: ok ? '' : 'output missing',
    );
  }

  Future<bool> _remuxPipeMetadata({
    required String encodedTmp,
    required String originalInput,
    required String finalOutput,
    required bool copyMetadata,
    required bool copyArtwork,
  }) async {
    final args = <String>[
      '-hide_banner',
      '-loglevel',
      'error',
      '-y',
      '-i',
      encodedTmp,
      '-i',
      originalInput,
      '-map',
      '0:a:0',
      if (copyArtwork) ...[
        '-map',
        '1:v?',
        '-disposition:v:0',
        'attached_pic',
      ],
      '-c',
      'copy',
      '-map_metadata',
      copyMetadata ? '1' : '-1',
      '-movflags',
      '+faststart',
      finalOutput,
    ];
    try {
      final proc = await Process.start(
        FfmpegManager.exePath(ffmpegDir),
        args,
        workingDirectory: ffmpegDir,
        includeParentEnvironment: true,
      );
      _activeProcs.add(proc);
      final code = await proc.exitCode;
      _activeProcs.remove(proc);
      return code == 0 && File(finalOutput).existsSync();
    } catch (_) {
      return false;
    }
  }

  Future<bool> _isBenignTailWatermark(
    Job job,
    double? inputDuration,
    List<String> errorLines,
  ) async {
    if (errorLines.isEmpty) return false;
    if (!errorLines.every(isFlacFrameDecodeError)) return false;
    if (inputDuration == null || inputDuration <= 0) return false;
    final outDur = await MediaProbe.duration(ffmpegDir, job.outputPath);
    if (outDur == null) return false;
    return (inputDuration - outDur).abs() <= 2.0;
  }

  void _cleanupPartial(String path) {
    try {
      final f = File(path);
      if (f.existsSync()) f.deleteSync();
    } catch (_) {}
  }
}
