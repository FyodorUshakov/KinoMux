import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/l10n_helper.dart';
import '../models/app_locale.dart';
import '../models/app_mode.dart';
import '../models/audio_settings.dart';
import '../models/concat_settings.dart';
import '../models/job.dart';
import '../models/mux_settings.dart';
import '../models/preset.dart';
import '../models/queue_item.dart';
import '../models/theme_settings.dart';
import '../models/video_settings.dart';
import '../services/ffmpeg_manager.dart';
import '../services/job_builder.dart';
import '../services/probe.dart';
import '../services/qaac_manager.dart';
import '../services/task_runner.dart';
import '../services/wallpaper_color.dart';
import '../services/window_controls.dart';

class DropImportResult {
  const DropImportResult({
    required this.added,
    required this.skipped,
    required this.addedPaths,
  });

  final int added;
  final int skipped;
  final List<String> addedPaths;
}

/// Central application controller: per-mode queues, presets, dual engines (FFmpeg + qaac),
/// settings persistence, and batch job execution.
class KinoController extends ChangeNotifier {
  KinoController({bool autoInit = true}) {
    if (autoInit) {
      _restore();
    } else {
      _ready.complete();
    }
  }

  AppMode mode = AppMode.audio;
  AudioSettings audio = AudioSettings();
  VideoSettings video = VideoSettings();
  MuxSettings mux = MuxSettings();
  ConcatSettings concat = ConcatSettings();

  // Independent queues per mode (switching modes never wipes your queue).
  final Map<AppMode, List<QueueItem>> _queues = {
    AppMode.audio: [],
    AppMode.video: [],
    AppMode.concat: [],
  };

  // Mux inputs
  String muxVideoFile = '';
  final List<String> muxAudioFiles = [];
  final List<String> muxSubtitleFiles = [];

  final List<String> logLines = [];
  final List<UserPreset> customPresets = [];

  // UI chrome state
  bool sidebarCollapsed = false;
  bool showLog = false;
  bool showCommandPreview = false;

  // Execution state
  bool running = false;
  bool cancelRequested = false;
  int doneCount = 0;
  int failedCount = 0;
  int totalJobs = 0;
  DateTime? startedAt;

  // Output & concurrency
  String outDir = '';
  int maxWorkers = 2;

  // Engine state: FFmpeg
  bool ffmpegReady = false;
  String ffmpegDir = '';
  String ffmpegStatus = '';
  String userFfmpegDir = '';
  Set<String> hwEncoders = {};
  bool aacAtSupported = false;
  bool engineDetecting = false;

  // Engine state: qaac (Windows)
  bool qaacReady = false;
  String qaacDir = '';
  String qaacStatus = '';
  String userQaacDir = '';

  // Locale & theme
  AppLocale locale = AppLocale.zhHans;
  ThemeSettings theme = ThemeSettings();
  bool wallpaperExtracting = false;

  final ValueNotifier<Color> themeSeed =
      ValueNotifier<Color>(ThemeSettings.defaultPreset);
  final ValueNotifier<ThemeMode> themeModeNotifier =
      ValueNotifier<ThemeMode>(ThemeMode.system);
  final ValueNotifier<Locale> localeNotifier =
      ValueNotifier<Locale>(const Locale('zh', 'CN'));

  /// Fine-grained notifiers for high-frequency updates (avoid full-screen rebuilds).
  final ValueNotifier<int> logRevision = ValueNotifier<int>(0);
  final ValueNotifier<int> progressRevision = ValueNotifier<int>(0);

  final Map<String, double> _jobProgress = {};
  List<Job> _jobs = [];
  List<QueueItem?> _jobItems = [];
  int _nextJob = 0;
  int _active = 0;
  Completer<void>? _batchDone;
  final List<TaskRunner> _runners = [];
  String? _concatListFile;
  final Completer<void> _ready = Completer<void>();
  Timer? _logNotifyTimer;
  Timer? _progressNotifyTimer;
  bool _disposed = false;

  Future<void> get ready => _ready.future;

  static const _prefsCommon = 'kinomux_common_v2';
  static const _prefsAudio = 'kinomux_audio_v2';
  static const _prefsVideo = 'kinomux_video_v2';
  static const _prefsMux = 'kinomux_mux_v2';
  static const _prefsConcat = 'kinomux_concat_v2';
  static const _prefsTheme = 'kinomux_theme_v2';
  static const _prefsPresets = 'kinomux_presets_v2';

  List<QueueItem> get items => _queues[mode] ?? const [];

  bool get hasFailedItems =>
      items.any((item) => item.status == FileStatus.failed);

  /// True on Windows when qaac64.exe was found on disk but `--check` failed
  /// (typically due to missing Apple CoreAudioToolbox runtime).
  bool get qaacHasBinaryButBroken =>
      QaacManager.supported && qaacDir.isNotEmpty && !qaacReady;

  /// Extracts a concise version token from `ffmpeg -version` first line.
  String get ffmpegShortVersion {
    final m = RegExp(r'ffmpeg version\s+([^\s]+)', caseSensitive: false)
        .firstMatch(ffmpegStatus);
    if (m == null) return '';
    final raw = m.group(1)!;
    // Trim long build suffixes like `7.1.1-essentials_build-www.gyan.dev`
    final dash = raw.indexOf('-');
    if (dash > 0 && RegExp(r'^\d+\.\d+').hasMatch(raw.substring(0, dash))) {
      return raw.substring(0, dash);
    }
    return raw.length > 20 ? '${raw.substring(0, 20)}…' : raw;
  }

  /// Extracts a concise version token from `qaac64 --check` first line.
  String get qaacShortVersion {
    final m = RegExp(r'qaac\s+([0-9][^\s,]*)', caseSensitive: false)
        .firstMatch(qaacStatus);
    return m?.group(1) ?? '';
  }

  List<UserPreset> presetsFor(AppMode m) {
    final builtIn = UserPreset.builtInPresets(qaacAvailable: qaacReady)
        .where((p) => p.mode == m);
    final user = customPresets.where((p) => p.mode == m);
    return [...builtIn, ...user];
  }

  // ------------------------------------------------------------- Mode & Chrome

  void setMode(AppMode m) {
    if (running || m == mode) return;
    mode = m;
    notifyListeners();
  }

  void toggleSidebar() {
    sidebarCollapsed = !sidebarCollapsed;
    _saveCommon();
    notifyListeners();
  }

  void setLogVisible(bool visible) {
    showLog = visible;
    notifyListeners();
  }

  void toggleCommandPreview() {
    showCommandPreview = !showCommandPreview;
    notifyListeners();
  }

  void setLocale(AppLocale l) {
    if (l == locale) return;
    locale = l;
    localeNotifier.value = l.locale;
    _saveCommon();
    notifyListeners();
  }

  // ------------------------------------------------------------- Queue

  bool acceptsFile(String path) {
    switch (mode) {
      case AppMode.audio:
        // Accept both audio AND video files (video extracts audio).
        return isAudioExtension(path) || isVideoExtension(path);
      case AppMode.video:
        return isVideoExtension(path);
      case AppMode.mux:
        return isVideoExtension(path) ||
            isAudioExtension(path) ||
            isSubtitleExtension(path);
      case AppMode.concat:
        return concat.kind == ConcatKind.audio
            ? isAudioExtension(path)
            : (isVideoExtension(path) || isAudioExtension(path));
    }
  }

  DropImportResult addFiles(List<String> paths) {
    if (running || paths.isEmpty) {
      return const DropImportResult(added: 0, skipped: 0, addedPaths: []);
    }
    if (mode == AppMode.mux) {
      return _addMuxFiles(paths);
    }
    final targetMode = mode;
    final list = _queues[targetMode]!;
    final existing = list.map((e) => e.path).toSet();
    final addedPaths = <String>[];
    var skipped = 0;
    for (final p in paths) {
      if (acceptsFile(p) && !existing.contains(p)) {
        final item = QueueItem(p);
        list.add(item);
        existing.add(p);
        addedPaths.add(p);
        _initItemMeta(item, targetMode);
      } else {
        skipped++;
      }
    }
    if (addedPaths.isNotEmpty) {
      notifyListeners();
    }
    return DropImportResult(
      added: addedPaths.length,
      skipped: skipped,
      addedPaths: addedPaths,
    );
  }

  DropImportResult _addMuxFiles(List<String> paths) {
    final addedPaths = <String>[];
    var skipped = 0;
    for (final p in paths) {
      if (isVideoExtension(p) && muxVideoFile.isEmpty) {
        muxVideoFile = p;
        addedPaths.add(p);
      } else if (isAudioExtension(p) && !muxAudioFiles.contains(p)) {
        muxAudioFiles.add(p);
        addedPaths.add(p);
      } else if (isSubtitleExtension(p) && !muxSubtitleFiles.contains(p)) {
        muxSubtitleFiles.add(p);
        addedPaths.add(p);
      } else {
        skipped++;
      }
    }
    if (addedPaths.isNotEmpty) notifyListeners();
    return DropImportResult(
      added: addedPaths.length,
      skipped: skipped,
      addedPaths: addedPaths,
    );
  }

  Future<DropImportResult> addFolder(String dir) async {
    if (running) {
      return const DropImportResult(added: 0, skipped: 0, addedPaths: []);
    }
    final found = <String>[];
    var ignoredInDir = 0;
    try {
      await for (final entity
          in Directory(dir).list(recursive: true, followLinks: false)) {
        if (entity is File) {
          if (acceptsFile(entity.path)) {
            found.add(entity.path);
          } else {
            ignoredInDir++;
          }
        }
      }
    } catch (e) {
      addLog('[warn] $e');
    }
    found.sort();
    final res = addFiles(found);
    return DropImportResult(
      added: res.added,
      skipped: res.skipped + (res.added == 0 ? ignoredInDir : 0),
      addedPaths: res.addedPaths,
    );
  }

  /// Handles mixed dropped files and folders in one pass and reports counts.
  Future<DropImportResult> addDroppedPaths(List<String> paths) async {
    if (running || paths.isEmpty) {
      return const DropImportResult(added: 0, skipped: 0, addedPaths: []);
    }
    var totalAdded = 0;
    var totalSkipped = 0;
    final addedPaths = <String>[];
    final looseFiles = <String>[];

    for (final path in paths) {
      bool isDir = false;
      try {
        isDir = await Directory(path).exists();
      } catch (_) {}
      if (isDir) {
        final r = await addFolder(path);
        totalAdded += r.added;
        totalSkipped += r.skipped;
        addedPaths.addAll(r.addedPaths);
      } else {
        looseFiles.add(path);
      }
    }

    if (looseFiles.isNotEmpty) {
      final r = addFiles(looseFiles);
      totalAdded += r.added;
      totalSkipped += r.skipped;
      addedPaths.addAll(r.addedPaths);
    }

    return DropImportResult(
      added: totalAdded,
      skipped: totalSkipped,
      addedPaths: addedPaths,
    );
  }

  void removeAt(int index) {
    if (running || mode == AppMode.mux) return;
    final list = _queues[mode]!;
    if (index < 0 || index >= list.length) return;
    list.removeAt(index);
    notifyListeners();
  }

  void reorderItem(int oldIndex, int newIndex) {
    if (running || mode == AppMode.mux) return;
    final list = _queues[mode]!;
    if (oldIndex < 0 || oldIndex >= list.length) return;
    final target = newIndex.clamp(0, list.length - 1);
    final item = list.removeAt(oldIndex);
    list.insert(target, item);
    notifyListeners();
  }

  void clearQueue() {
    if (running) return;
    if (mode == AppMode.mux) {
      muxVideoFile = '';
      muxAudioFiles.clear();
      muxSubtitleFiles.clear();
    } else {
      _queues[mode]!.clear();
    }
    doneCount = 0;
    failedCount = 0;
    totalJobs = 0;
    WindowControls.setTaskbarProgress(TaskbarProgressState.none);
    notifyListeners();
  }

  // ------------------------------------------------------------- Mux Inputs

  void setMuxVideo(String path) {
    if (running) return;
    muxVideoFile = path;
    notifyListeners();
  }

  void addMuxAudio(String path) {
    if (running || muxAudioFiles.contains(path)) return;
    muxAudioFiles.add(path);
    notifyListeners();
  }

  void removeMuxAudioAt(int index) {
    if (running) return;
    muxAudioFiles.removeAt(index);
    notifyListeners();
  }

  void addMuxSubtitle(String path) {
    if (running || muxSubtitleFiles.contains(path)) return;
    muxSubtitleFiles.add(path);
    notifyListeners();
  }

  void removeMuxSubtitleAt(int index) {
    if (running) return;
    muxSubtitleFiles.removeAt(index);
    notifyListeners();
  }

  // ------------------------------------------------------------- Probing

  void _initItemMeta(QueueItem item, AppMode targetMode) {
    item.format = extensionOf(item.path);
    _probeItemMeta(item, targetMode);
  }

  bool _itemStillInQueue(QueueItem item, AppMode targetMode) =>
      !_disposed && (_queues[targetMode]?.contains(item) ?? false);

  Future<void> _probeItemMeta(QueueItem item, AppMode targetMode) async {
    try {
      final bytes = await File(item.path).length();
      if (!_itemStillInQueue(item, targetMode)) return;
      item.sizeMb = bytes / (1024 * 1024);
      item.markChanged();
    } catch (_) {}

    if (!_itemStillInQueue(item, targetMode)) return;

    var dir = ffmpegDir;
    if (dir.isEmpty) {
      try {
        dir = await FfmpegManager.resolveEngine(userDir: userFfmpegDir);
      } catch (_) {
        return;
      }
    }
    if (!_itemStillInQueue(item, targetMode)) return;

    final info = await MediaProbe.scheduleInfo(
      dir,
      item.path,
      isCancelled: () => !_itemStillInQueue(item, targetMode),
    );
    if (info == null || !_itemStillInQueue(item, targetMode)) return;
    item.durationSec = info.durationSec;
    item.bitrateKbps = info.bitrateKbps;
    item.audioCodec = info.audioCodec;
    item.videoCodec = info.videoCodec;
    item.resolution = info.resolution;
    item.width = info.width;
    item.height = info.height;
    item.bitDepthLabel = info.bitDepthLabel;
    item.sampleRate = info.sampleRate;
    item.channels = info.channels;
    item.hasAudio = info.hasAudio;
    item.hasVideo = info.hasVideo;
    item.markChanged();
  }

  // ------------------------------------------------------------- Command Preview

  String get commandPreview {
    final previewDir = outDir.trim().isEmpty ? '.' : outDir.trim();
    switch (mode) {
      case AppMode.audio:
        final sample = items.isNotEmpty
            ? items.first
            : QueueItem(audio.usesQaac ? 'input.flac' : 'input.flac');
        return JobBuilder.audioJob(audio, sample, previewDir).displayCommand;
      case AppMode.video:
        final sample =
            items.isNotEmpty ? items.first : QueueItem('input.mp4');
        return JobBuilder.videoJob(video, sample, previewDir).displayCommand;
      case AppMode.mux:
        final v = muxVideoFile.isNotEmpty ? muxVideoFile : 'video.mkv';
        final job = JobBuilder.muxJob(
          mux,
          v,
          muxAudioFiles,
          muxSubtitleFiles,
          previewDir,
        );
        return job?.displayCommand ?? '';
      case AppMode.concat:
        final list = items.length >= 2
            ? items
            : [QueueItem('part1.mp4'), QueueItem('part2.mp4')];
        final job = JobBuilder.concatJob(
          concat,
          list,
          previewDir,
          listFile: 'list.txt',
          allHaveAudio: list.every((i) => i.hasAudio),
        );
        return job?.displayCommand ?? '';
    }
  }

  // ------------------------------------------------------------- Presets

  void applyPreset(UserPreset preset) {
    if (running) return;
    if (preset.mode == AppMode.audio) {
      audio = AudioSettings.fromJson(preset.payload);
      if (audio.usesQaac && !qaacReady) {
        audio.aacBackend = AacBackend.ffmpeg;
      }
      _persist(_prefsAudio, audio.encode());
    } else if (preset.mode == AppMode.video) {
      video = VideoSettings.fromJson(preset.payload);
      _syncHwEncoderForCodec();
      _persist(_prefsVideo, video.encode());
    }
    notifyListeners();
  }

  void saveCurrentAsPreset(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    if (mode != AppMode.audio && mode != AppMode.video) return;
    final payload = mode == AppMode.audio ? audio.toJson() : video.toJson();
    customPresets.add(UserPreset(
      id: 'user_${DateTime.now().millisecondsSinceEpoch}',
      name: trimmed,
      mode: mode,
      payload: payload,
    ));
    _persist(_prefsPresets, UserPreset.encodeList(customPresets));
    notifyListeners();
  }

  void deletePreset(String id) {
    customPresets.removeWhere((p) => p.id == id);
    _persist(_prefsPresets, UserPreset.encodeList(customPresets));
    notifyListeners();
  }

  // ------------------------------------------------------------- Settings Updates

  void updateAudio(void Function(AudioSettings) change) {
    change(audio);
    notifyListeners();
    _persist(_prefsAudio, audio.encode());
  }

  void updateVideo(void Function(VideoSettings) change) {
    final prevCodec = video.codec;
    change(video);
    if (video.codec != prevCodec) {
      _syncHwEncoderForCodec();
    }
    notifyListeners();
    _persist(_prefsVideo, video.encode());
  }

  void _syncHwEncoderForCodec() {
    final matches = matchingHwEncoders(video.codec, hwEncoders);
    if (matches.isEmpty) {
      video.hwAccel = false;
      video.hwEncoder = '';
    } else {
      if (!matches.contains(video.hwEncoder)) {
        video.hwEncoder = matches.first;
        video.hwPreset = defaultHwPreset(video.hwEncoder);
      }
    }
  }

  void updateMux(void Function(MuxSettings) change) {
    change(mux);
    notifyListeners();
    _persist(_prefsMux, mux.encode());
  }

  void updateConcat(void Function(ConcatSettings) change) {
    change(concat);
    notifyListeners();
    _persist(_prefsConcat, concat.encode());
  }

  void updateCommon(void Function() change) {
    change();
    notifyListeners();
    _saveCommon();
  }

  // ------------------------------------------------------------- Theme

  void setThemeMode(AppThemeMode m) {
    theme.mode = m;
    themeModeNotifier.value = m.materialMode;
    _persist(_prefsTheme, theme.encode());
    notifyListeners();
  }

  void setPresetTheme(int index) {
    theme
      ..source = ThemeSource.preset
      ..presetIndex = index.clamp(0, ThemeSettings.presets.length - 1);
    themeSeed.value = theme.seed;
    _persist(_prefsTheme, theme.encode());
    notifyListeners();
  }

  void setCustomTheme(Color color) {
    theme
      ..source = ThemeSource.custom
      ..customColor = color;
    themeSeed.value = theme.seed;
    _persist(_prefsTheme, theme.encode());
    notifyListeners();
  }

  Future<bool> applyWallpaperTheme() async {
    if (!WallpaperColor.supported) return false;
    wallpaperExtracting = true;
    notifyListeners();
    var dir = ffmpegDir;
    if (dir.isEmpty) {
      try {
        dir = await FfmpegManager.resolveEngine(userDir: userFfmpegDir);
      } catch (_) {}
    }
    final color = await WallpaperColor.extract(ffmpegDir: dir);
    wallpaperExtracting = false;
    if (color != null) {
      theme
        ..source = ThemeSource.wallpaper
        ..wallpaperColor = color;
      themeSeed.value = theme.seed;
      _persist(_prefsTheme, theme.encode());
      notifyListeners();
      return true;
    }
    notifyListeners();
    return false;
  }

  // ------------------------------------------------------------- Engines

  Future<void> refreshEngines({bool forceHwProbe = false}) async {
    engineDetecting = true;
    notifyListeners();

    await Future.wait([
      _refreshFfmpeg(forceHwProbe: forceHwProbe),
      _refreshQaac(),
    ]);

    _syncHwEncoderForCodec();
    engineDetecting = false;
    notifyListeners();
  }

  Future<void> _refreshFfmpeg({bool forceHwProbe = false}) async {
    try {
      final dir = await FfmpegManager.resolveEngine(userDir: userFfmpegDir);
      ffmpegDir = dir;
      ffmpegReady = true;
      ffmpegStatus = await FfmpegManager.version(dir);
      hwEncoders = await FfmpegManager.hardwareEncoders(
        dir,
        forceRefresh: forceHwProbe,
      );
      aacAtSupported = FfmpegManager.supportsAacAt(dir);
    } catch (e) {
      ffmpegDir = '';
      ffmpegReady = false;
      ffmpegStatus = e.toString();
      hwEncoders = {};
      aacAtSupported = false;
    }
  }

  Future<void> _refreshQaac() async {
    if (!QaacManager.supported) {
      qaacReady = false;
      qaacDir = '';
      qaacStatus = 'Windows only';
      return;
    }
    try {
      final dir = await QaacManager.resolveEngine(userDir: userQaacDir);
      final check = await QaacManager.check(dir);
      qaacDir = dir;
      qaacReady = check.ok;
      qaacStatus = check.status;
    } catch (e) {
      qaacDir = '';
      qaacReady = false;
      qaacStatus = e.toString();
    }
  }

  void resetFfmpegDir() {
    userFfmpegDir = '';
    _saveCommon();
    refreshEngines(forceHwProbe: true);
  }

  void resetQaacDir() {
    userQaacDir = '';
    _saveCommon();
    refreshEngines();
  }

  // ------------------------------------------------------------- Logging

  void _scheduleLogNotify() {
    if (_disposed || _logNotifyTimer != null) return;
    _logNotifyTimer = Timer(const Duration(milliseconds: 60), () {
      _logNotifyTimer = null;
      if (!_disposed) logRevision.value++;
    });
  }

  void _flushLogNotify() {
    _logNotifyTimer?.cancel();
    _logNotifyTimer = null;
    if (!_disposed) logRevision.value++;
  }

  void _scheduleProgressNotify() {
    if (_disposed || _progressNotifyTimer != null) return;
    _progressNotifyTimer = Timer(const Duration(milliseconds: 50), () {
      _progressNotifyTimer = null;
      if (_disposed) return;
      progressRevision.value++;
      if (running) {
        final p = overallProgress;
        WindowControls.setTaskbarProgress(
          p > 0
              ? TaskbarProgressState.normal
              : TaskbarProgressState.indeterminate,
          p,
        );
      }
    });
  }

  void _flushProgressNotify() {
    _progressNotifyTimer?.cancel();
    _progressNotifyTimer = null;
    if (!_disposed) progressRevision.value++;
  }

  void addLog(String line) {
    final now = DateTime.now();
    final ts = '${now.hour.toString().padLeft(2, '0')}:'
        '${now.minute.toString().padLeft(2, '0')}:'
        '${now.second.toString().padLeft(2, '0')}';
    logLines.add('[$ts] $line');
    if (logLines.length > 3000) {
      logLines.removeRange(0, logLines.length - 3000);
    }
    _scheduleLogNotify();
  }

  void clearLog() {
    logLines.clear();
    _flushLogNotify();
  }

  // ------------------------------------------------------------- Execution

  bool get canStart {
    if (running) return false;
    return switch (mode) {
      AppMode.audio || AppMode.video => items.isNotEmpty,
      AppMode.mux => muxVideoFile.isNotEmpty,
      AppMode.concat => items.length >= 2,
    };
  }

  double get overallProgress {
    if (!running || totalJobs == 0) return 0;
    var sum = 0.0;
    for (final j in _jobs) {
      sum += _jobProgress[j.outputPath] ?? 0;
    }
    return (sum / totalJobs).clamp(0.0, 1.0);
  }

  Future<void> start({bool onlyFailed = false}) async {
    if (running) return;
    if (!onlyFailed && !canStart) return;

    final targetItems = (mode == AppMode.audio || mode == AppMode.video)
        ? (onlyFailed
            ? items.where((i) => i.status == FileStatus.failed).toList()
            : List<QueueItem>.of(items))
        : List<QueueItem>.of(items);

    if ((mode == AppMode.audio || mode == AppMode.video) &&
        targetItems.isEmpty) {
      return;
    }

    running = true;
    cancelRequested = false;
    startedAt = DateTime.now();
    WindowControls.setTaskbarProgress(TaskbarProgressState.indeterminate);
    notifyListeners();

    // Ensure required engines are ready
    final needsQaac = mode == AppMode.audio && audio.usesQaac;
    final needsFfmpeg = !needsQaac ||
        targetItems.any((i) => audio.needsQaacPipe(i.path));

    if (needsFfmpeg && !ffmpegReady) {
      await _refreshFfmpeg();
    }
    if (needsQaac && !qaacReady) {
      await _refreshQaac();
    }

    if (needsFfmpeg && !ffmpegReady) {
      addLog('[error] FFmpeg not available: $ffmpegStatus');
      running = false;
      WindowControls.setTaskbarProgress(TaskbarProgressState.error, 1.0);
      _flushLogNotify();
      notifyListeners();
      return;
    }
    if (needsQaac && !qaacReady) {
      addLog('[error] qaac not available: $qaacStatus');
      running = false;
      WindowControls.setTaskbarProgress(TaskbarProgressState.error, 1.0);
      _flushLogNotify();
      notifyListeners();
      return;
    }
    if (cancelRequested) {
      running = false;
      WindowControls.setTaskbarProgress(TaskbarProgressState.none);
      notifyListeners();
      return;
    }

    final out = outDir.trim();
    if (out.isNotEmpty) {
      try {
        Directory(out).createSync(recursive: true);
      } catch (_) {}
    }

    // Prepare concat metadata / list file
    (int, int)? concatTarget;
    var concatAllAudio = true;
    if (mode == AppMode.concat) {
      if (!concat.reEncode) {
        _concatListFile = await JobBuilder.writeConcatList(
          [for (final i in items) i.path],
        );
      } else if (concat.kind == ConcatKind.video) {
        final sizes = <(int, int)>[];
        for (final item in items) {
          if (item.width == null || item.height == null) {
            final info = await MediaProbe.info(ffmpegDir, item.path);
            if (info != null) {
              item.width = info.width;
              item.height = info.height;
              item.durationSec ??= info.durationSec;
              item.hasAudio = info.hasAudio;
            }
          }
          if (item.width != null && item.height != null) {
            sizes.add((item.width!, item.height!));
          }
          if (!item.hasAudio) concatAllAudio = false;
        }
        if (sizes.isNotEmpty) {
          sizes.sort((a, b) => (a.$1 * a.$2).compareTo(b.$1 * b.$2));
          concatTarget = sizes.last;
        }
      }
    }

    // Build jobs & item mapping
    _jobs = [];
    _jobItems = [];
    switch (mode) {
      case AppMode.audio:
        for (final item in targetItems) {
          final j = JobBuilder.audioJob(audio, item, outDir);
          _jobs.add(j);
          _jobItems.add(item);
          item.outputPath = j.outputPath;
        }
      case AppMode.video:
        for (final item in targetItems) {
          final j = JobBuilder.videoJob(video, item, outDir);
          _jobs.add(j);
          _jobItems.add(item);
          item.outputPath = j.outputPath;
        }
      case AppMode.mux:
        final j = JobBuilder.muxJob(
          mux,
          muxVideoFile,
          muxAudioFiles,
          muxSubtitleFiles,
          outDir,
        );
        if (j != null) {
          _jobs.add(j);
          _jobItems.add(null);
        }
      case AppMode.concat:
        final j = JobBuilder.concatJob(
          concat,
          items,
          outDir,
          listFile: _concatListFile ?? '',
          targetResolution: concatTarget,
          allHaveAudio: concatAllAudio,
        );
        if (j != null) {
          _jobs.add(j);
          _jobItems.add(null);
          for (final item in items) {
            item.outputPath = j.outputPath;
          }
        }
    }

    totalJobs = _jobs.length;
    doneCount = 0;
    failedCount = 0;
    _jobProgress.clear();
    for (final j in _jobs) {
      _jobProgress[j.outputPath] = 0;
    }
    for (final item in targetItems) {
      item.status = FileStatus.queued;
      item.progress = 0;
      item.hasWarning = false;
      item.detail = '';
      item.markChanged();
    }

    _nextJob = 0;
    _active = 0;
    _batchDone = Completer<void>();
    _runners.clear();

    addLog(l10n((a) => a.logStarted(totalJobs), 'Started: $totalJobs'));
    _flushLogNotify();
    _flushProgressNotify();
    notifyListeners();

    final workers = (mode == AppMode.audio || mode == AppMode.video)
        ? maxWorkers.clamp(1, totalJobs)
        : 1;
    for (var i = 0; i < workers; i++) {
      _worker();
    }
    await _batchDone!.future;

    final cancelled = cancelRequested;
    running = false;
    _runners.clear();
    _cleanupConcatList();

    if (cancelled) {
      WindowControls.setTaskbarProgress(TaskbarProgressState.none);
      addLog(l10n((a) => a.logStopped(doneCount), 'Stopped ($doneCount done)'));
    } else {
      WindowControls.setTaskbarProgress(
        failedCount > 0
            ? TaskbarProgressState.error
            : TaskbarProgressState.none,
        1.0,
      );
      addLog(l10n(
        (a) => a.logDoneAll(doneCount, failedCount),
        'Finished: $doneCount ok, $failedCount failed',
      ));
    }
    _flushLogNotify();
    _flushProgressNotify();
    if (!_disposed) notifyListeners();
  }

  void stop() {
    if (!running) return;
    cancelRequested = true;
    for (final r in List<TaskRunner>.of(_runners)) {
      r.killAll();
    }
    WindowControls.setTaskbarProgress(TaskbarProgressState.none);
    if (!_disposed) notifyListeners();
  }

  void _worker() async {
    while (!cancelRequested) {
      final idx = _nextJob++;
      if (idx >= _jobs.length) break;
      _active++;
      await _runIndex(idx);
      _active--;
    }
    if (_active == 0 && _batchDone != null && !_batchDone!.isCompleted) {
      _batchDone!.complete();
    }
  }

  Future<void> _runIndex(int idx) async {
    final job = _jobs[idx];
    final item = _jobItems[idx];

    if (item != null) {
      item.status = FileStatus.running;
      item.progress = 0;
      item.markChanged();
    } else if (mode == AppMode.concat) {
      for (final i in items) {
        i.status = FileStatus.running;
        i.progress = 0;
        i.markChanged();
      }
    }
    _scheduleProgressNotify();

    final jobRunner = TaskRunner(
      ffmpegDir: ffmpegDir,
      qaacDir: qaacDir,
      onLog: addLog,
      onProgress: (p) {
        _jobProgress[job.outputPath] = p;
        if (item != null) {
          item.progress = p;
          item.markChanged();
        } else if (mode == AppMode.concat) {
          for (final i in items) {
            i.progress = p;
            i.markChanged();
          }
        }
        _scheduleProgressNotify();
      },
      isCancelled: () => cancelRequested,
    );
    _runners.add(jobRunner);

    final result = await jobRunner.run(job);
    _runners.remove(jobRunner);

    if (result.cancelled || cancelRequested) {
      _jobProgress[job.outputPath] = 0;
      if (item != null) {
        item.status = FileStatus.cancelled;
        item.progress = 0;
        item.markChanged();
      } else if (mode == AppMode.concat) {
        for (final i in items) {
          i.status = FileStatus.cancelled;
          i.progress = 0;
          i.markChanged();
        }
      }
      _flushProgressNotify();
      return;
    }

    if (result.ok) {
      doneCount++;
      _jobProgress[job.outputPath] = 1.0;
      if (result.benignTailWatermark) {
        addLog('  ${l10n((a) => a.logTailWatermark, 'Ignored trailing FLAC data')}');
      } else if (result.hasDecodeWarning) {
        addLog('  [warn] ${l10n((a) => a.logDecodeWarn, 'Decode warnings encountered')}');
      }
      if (item != null) {
        item.status = FileStatus.done;
        item.progress = 1.0;
        item.hasWarning = result.hasDecodeWarning;
        item.markChanged();
      } else if (mode == AppMode.concat) {
        for (final i in items) {
          i.status = FileStatus.done;
          i.progress = 1.0;
          i.hasWarning = result.hasDecodeWarning;
          i.markChanged();
        }
      }
    } else {
      failedCount++;
      if (item != null) {
        item.status = FileStatus.failed;
        item.detail = result.errorText;
        item.markChanged();
      } else if (mode == AppMode.concat) {
        for (final i in items) {
          i.status = FileStatus.failed;
          i.detail = result.errorText;
          i.markChanged();
        }
      }
      addLog('[error] ${job.label} (${result.errorText})');
    }
    _flushProgressNotify();
    _flushLogNotify();
  }

  void _cleanupConcatList() {
    if (_concatListFile == null) return;
    try {
      final f = File(_concatListFile!);
      final parent = f.parent;
      if (f.existsSync()) f.deleteSync();
      if (parent.existsSync()) parent.deleteSync();
    } catch (_) {}
    _concatListFile = null;
  }

  // ------------------------------------------------------------- Persistence

  Future<void> _restore() async {
    try {
      final p = await SharedPreferences.getInstance();
      audio = AudioSettings.decode(p.getString(_prefsAudio) ?? '');
      video = VideoSettings.decode(p.getString(_prefsVideo) ?? '');
      mux = MuxSettings.decode(p.getString(_prefsMux) ?? '');
      concat = ConcatSettings.decode(p.getString(_prefsConcat) ?? '');
      theme = ThemeSettings.decode(p.getString(_prefsTheme) ?? '');
      themeSeed.value = theme.seed;
      themeModeNotifier.value = theme.mode.materialMode;
      customPresets
        ..clear()
        ..addAll(UserPreset.decodeList(p.getString(_prefsPresets) ?? ''));

      final common = p.getString(_prefsCommon);
      if (common != null) {
        final j = jsonDecode(common) as Map<String, dynamic>;
        userFfmpegDir = (j['userFfmpegDir'] as String?) ?? '';
        userQaacDir = (j['userQaacDir'] as String?) ?? '';
        outDir = (j['outDir'] as String?) ?? '';
        maxWorkers = ((j['maxWorkers'] as num?)?.toInt() ?? 2).clamp(1, 8);
        sidebarCollapsed = (j['sidebarCollapsed'] as bool?) ?? false;
        locale = AppLocale.values.asNameMap()[j['locale']] ?? AppLocale.zhHans;
        localeNotifier.value = locale.locale;
      }
    } catch (_) {}

    if (!_disposed) notifyListeners();
    await refreshEngines();
    if (!_ready.isCompleted) _ready.complete();
  }

  void _saveCommon() {
    _persist(
      _prefsCommon,
      jsonEncode({
        'userFfmpegDir': userFfmpegDir,
        'userQaacDir': userQaacDir,
        'outDir': outDir,
        'maxWorkers': maxWorkers,
        'sidebarCollapsed': sidebarCollapsed,
        'locale': locale.name,
      }),
    );
  }

  void _persist(String key, String value) {
    SharedPreferences.getInstance().then((p) => p.setString(key, value));
  }

  @override
  void dispose() {
    _disposed = true;
    stop();
    _logNotifyTimer?.cancel();
    _progressNotifyTimer?.cancel();
    themeSeed.dispose();
    themeModeNotifier.dispose();
    localeNotifier.dispose();
    logRevision.dispose();
    progressRevision.dispose();
    super.dispose();
  }
}
