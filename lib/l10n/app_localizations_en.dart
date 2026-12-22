// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'KinoMux';

  @override
  String get modeAudio => 'Audio';

  @override
  String get modeVideo => 'Video';

  @override
  String get modeMux => 'Mux';

  @override
  String get modeConcat => 'Concat';

  @override
  String get panelQueue => 'Queue';

  @override
  String get panelOptions => 'Options';

  @override
  String get panelLog => 'Log';

  @override
  String itemCount(int n) {
    return '$n';
  }

  @override
  String get addFiles => 'Add files';

  @override
  String get addFolder => 'Add folder';

  @override
  String get clearQueue => 'Clear';

  @override
  String get retryFailed => 'Retry failed';

  @override
  String get revealInFolder => 'Show in folder';

  @override
  String get remove => 'Remove';

  @override
  String get dropHintAudio =>
      'Drop audio or video files here, or add from above';

  @override
  String get dropHintVideo => 'Drop video files here, or add from above';

  @override
  String get dropHintConcat => 'Drop at least 2 files; drag handles to reorder';

  @override
  String get dropMore => 'Drop more files or folders';

  @override
  String get statusQueued => 'Queued';

  @override
  String get statusRunning => 'Running';

  @override
  String get statusDone => 'Done';

  @override
  String get statusDoneWarn => 'Done (warn)';

  @override
  String get statusFailed => 'Failed';

  @override
  String get statusCancelled => 'Stopped';

  @override
  String get outputDir => 'Output';

  @override
  String get sameAsSource => 'Source folder';

  @override
  String get browse => 'Browse';

  @override
  String get resetDir => 'Use source folder';

  @override
  String get parallelJobs => 'Jobs';

  @override
  String get start => 'Start';

  @override
  String get stop => 'Stop';

  @override
  String get commandPreview => 'Command';

  @override
  String get copyCommand => 'Copy command';

  @override
  String get copied => 'Copied';

  @override
  String get extraArgs => 'Extra args';

  @override
  String get extraArgsHint => 'Optional flags appended to the command';

  @override
  String get preset => 'Preset';

  @override
  String get presetCustom => 'Current';

  @override
  String get savePreset => 'Save preset';

  @override
  String get presetName => 'Preset name';

  @override
  String get deletePreset => 'Delete preset';

  @override
  String get codec => 'Codec';

  @override
  String get aacBackend => 'AAC encoder';

  @override
  String get backendFfmpeg => 'FFmpeg';

  @override
  String get backendQaac => 'qaac (Apple)';

  @override
  String get backendAudioToolbox => 'AudioToolbox';

  @override
  String get qaacUnavailableHint =>
      'qaac64.exe not found; configure its path in Settings';

  @override
  String get qaacPipeHint =>
      'Non-native formats are decoded through an FFmpeg WAV pipe into qaac';

  @override
  String get qaacMode => 'Rate mode';

  @override
  String get qaacTvbr => 'TVBR';

  @override
  String get qaacCvbr => 'CVBR';

  @override
  String get qaacCbr => 'CBR';

  @override
  String get qaacAbr => 'ABR';

  @override
  String get qaacHe => 'HE-AAC';

  @override
  String get qaacQuality => 'TVBR quality';

  @override
  String get qaacHighestBitrate => 'Use highest available bitrate';

  @override
  String get qaacAdvanced => 'qaac options';

  @override
  String get qaacCopyArtwork => 'Copy artwork';

  @override
  String get qaacSmartPadding => 'Gapless smart padding';

  @override
  String get qaacThreading => 'Multithreading';

  @override
  String get qaacNice => 'Low process priority';

  @override
  String get qaacVerbose => 'Verbose log';

  @override
  String get qaacNormalize => 'Normalize (-N)';

  @override
  String get qaacLimiter => 'Peak limiter (--limiter)';

  @override
  String get qaacLowpass => 'Lowpass (Hz)';

  @override
  String get qaacGain => 'Gain (dB)';

  @override
  String get qaacDrc => 'DRC';

  @override
  String get qaacDrcHint => 'thresh:ratio:knee:attack:release';

  @override
  String get sampleRate => 'Sample rate';

  @override
  String get keepOriginal => 'Keep original';

  @override
  String get autoSelect => 'Auto';

  @override
  String get copyMetadata => 'Keep metadata';

  @override
  String get bitDepth => 'Bit depth';

  @override
  String get flacCompression => 'Compression';

  @override
  String get bitrateMode => 'Rate control';

  @override
  String get modeCbr => 'CBR';

  @override
  String get modeVbr => 'VBR';

  @override
  String get modeAbr => 'ABR';

  @override
  String get modeCrf => 'CRF';

  @override
  String get bitrate => 'Bitrate';

  @override
  String get maxBitrate => 'Max bitrate';

  @override
  String get vbrQuality => 'Quality';

  @override
  String get coverNotSupported =>
      'Container does not support cover art; artwork will be omitted';

  @override
  String get videoCodec => 'Video codec';

  @override
  String get codecCopy => 'Stream copy';

  @override
  String get hwAccel => 'Hardware encoding';

  @override
  String get hwEncoder => 'GPU encoder';

  @override
  String get hwNoneVerified =>
      'No working hardware encoder found on this device';

  @override
  String get hwPreset => 'HW preset';

  @override
  String get encodePreset => 'Preset';

  @override
  String get resolution => 'Resolution';

  @override
  String get customResolution => 'Custom';

  @override
  String get customWidth => 'Width';

  @override
  String get customHeight => 'Height';

  @override
  String get crfQuality => 'CRF';

  @override
  String get vtQuality => 'Quality (VideoToolbox)';

  @override
  String get frameRate => 'Frame rate';

  @override
  String get audioTrack => 'Audio track';

  @override
  String get trackKeep => 'Copy';

  @override
  String get trackAac => 'AAC';

  @override
  String get trackMp3 => 'MP3';

  @override
  String get trackOpus => 'Opus';

  @override
  String get trackNone => 'Remove';

  @override
  String get audioBitrate => 'Audio bitrate';

  @override
  String get pixCompat => 'yuv420p compatibility';

  @override
  String get muxVideoTrack => 'Video';

  @override
  String get muxAudioTracks => 'Audio tracks';

  @override
  String get muxSubTracks => 'Subtitles';

  @override
  String get selectFile => 'Select';

  @override
  String get addTrack => 'Add';

  @override
  String get container => 'Container';

  @override
  String get keepOrigAudio => 'Keep source audio';

  @override
  String get shortest => 'End at shortest track (-shortest)';

  @override
  String get muxEmptyVideo => 'Select a video file';

  @override
  String get muxOptional => 'Optional';

  @override
  String get concatKindVideo => 'Video';

  @override
  String get concatKindAudio => 'Audio';

  @override
  String get concatContainer => 'Container';

  @override
  String get concatReencode => 'Re-encode';

  @override
  String get concatReencodeHint =>
      'Enable when clips have mismatched codecs or sizes';

  @override
  String get engineReady => 'Ready';

  @override
  String get engineMissing => 'No FFmpeg';

  @override
  String get engines => 'Engines';

  @override
  String get ffmpegEngine => 'FFmpeg';

  @override
  String get qaacEngine => 'qaac (Windows)';

  @override
  String get detecting => 'Checking…';

  @override
  String get available => 'Available';

  @override
  String get unavailable => 'Not found';

  @override
  String get manualDir => 'Custom folder';

  @override
  String get manualDirHint => 'Leave empty for auto detection';

  @override
  String get restoreAuto => 'Auto';

  @override
  String get restoreDefault => 'Reset default';

  @override
  String get back => 'Back';

  @override
  String get recheck => 'Recheck';

  @override
  String get appearance => 'Appearance';

  @override
  String get themeMode => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get accentColor => 'Accent';

  @override
  String get fromWallpaper => 'From wallpaper';

  @override
  String get extracting => 'Sampling…';

  @override
  String get wallpaperOnlyWindows =>
      'Wallpaper sampling is only available on Windows';

  @override
  String get wallpaperFailed => 'Could not sample wallpaper color';

  @override
  String get customColor => 'Custom color';

  @override
  String get settings => 'Settings';

  @override
  String get language => 'Language';

  @override
  String get about => 'About';

  @override
  String get copyrightLine => 'Copyright © 2026 @FyodorUshakov';

  @override
  String get licenseNote =>
      'Licensed under MIT + NO CLAUDE (MITNC-1.0). FFmpeg and qaac are invoked externally and remain subject to their respective licenses.';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get close => 'Close';

  @override
  String get clearLog => 'Clear';

  @override
  String get copyLog => 'Copy';

  @override
  String get noLog => 'No output';

  @override
  String get expandSidebar => 'Expand sidebar';

  @override
  String get collapseSidebar => 'Collapse sidebar';

  @override
  String get showLog => 'Log';

  @override
  String logStarted(int n) {
    return 'Started: $n job(s)';
  }

  @override
  String logDoneAll(int ok, int fail) {
    return 'Finished: $ok ok, $fail failed';
  }

  @override
  String logStopped(int n) {
    return 'Stopped ($n done)';
  }

  @override
  String get logTailWatermark => 'Output intact; ignored trailing FLAC data';

  @override
  String get logDecodeWarn =>
      'Decode warnings encountered; check source integrity';

  @override
  String get statusReady => 'Ready';

  @override
  String get qaacOptionalUnconfigured => 'Not configured (optional)';

  @override
  String get qaacMissingRuntime => 'Missing Apple CoreAudio runtime';

  @override
  String get dropReleaseAdd => 'Release to add to queue';

  @override
  String get dropReleaseAppend => 'Release to append files';

  @override
  String dropAddedCount(int n) {
    return 'Added $n file(s)';
  }

  @override
  String dropAddedWithSkipped(int added, int skipped) {
    return 'Added $added file(s) ($skipped skipped)';
  }

  @override
  String get dropNoSupported => 'No supported files for current mode';

  @override
  String get exitConfirmTitle => 'Jobs in progress';

  @override
  String get exitConfirmBody =>
      'Encoding is still running. Stop all tasks and exit?';

  @override
  String get exitConfirmAction => 'Stop & Exit';
}
