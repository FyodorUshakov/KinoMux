import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_ko.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ja'),
    Locale('ko'),
    Locale('ru'),
    Locale('zh'),
    Locale('zh', 'TW'),
  ];

  /// No description provided for @appName.
  ///
  /// In zh, this message translates to:
  /// **'KinoMux'**
  String get appName;

  /// No description provided for @modeAudio.
  ///
  /// In zh, this message translates to:
  /// **'音频'**
  String get modeAudio;

  /// No description provided for @modeVideo.
  ///
  /// In zh, this message translates to:
  /// **'视频'**
  String get modeVideo;

  /// No description provided for @modeMux.
  ///
  /// In zh, this message translates to:
  /// **'封装'**
  String get modeMux;

  /// No description provided for @modeConcat.
  ///
  /// In zh, this message translates to:
  /// **'拼接'**
  String get modeConcat;

  /// No description provided for @panelQueue.
  ///
  /// In zh, this message translates to:
  /// **'队列'**
  String get panelQueue;

  /// No description provided for @panelOptions.
  ///
  /// In zh, this message translates to:
  /// **'参数'**
  String get panelOptions;

  /// No description provided for @panelLog.
  ///
  /// In zh, this message translates to:
  /// **'日志'**
  String get panelLog;

  /// No description provided for @itemCount.
  ///
  /// In zh, this message translates to:
  /// **'{n} 项'**
  String itemCount(int n);

  /// No description provided for @addFiles.
  ///
  /// In zh, this message translates to:
  /// **'添加文件'**
  String get addFiles;

  /// No description provided for @addFolder.
  ///
  /// In zh, this message translates to:
  /// **'添加文件夹'**
  String get addFolder;

  /// No description provided for @clearQueue.
  ///
  /// In zh, this message translates to:
  /// **'清空'**
  String get clearQueue;

  /// No description provided for @retryFailed.
  ///
  /// In zh, this message translates to:
  /// **'重试失败'**
  String get retryFailed;

  /// No description provided for @revealInFolder.
  ///
  /// In zh, this message translates to:
  /// **'打开所在目录'**
  String get revealInFolder;

  /// No description provided for @remove.
  ///
  /// In zh, this message translates to:
  /// **'移除'**
  String get remove;

  /// No description provided for @dropHintAudio.
  ///
  /// In zh, this message translates to:
  /// **'拖入音频或视频文件，或点击上方按钮添加'**
  String get dropHintAudio;

  /// No description provided for @dropHintVideo.
  ///
  /// In zh, this message translates to:
  /// **'拖入视频文件，或点击上方按钮添加'**
  String get dropHintVideo;

  /// No description provided for @dropHintConcat.
  ///
  /// In zh, this message translates to:
  /// **'拖入至少 2 个文件，可拖动调整拼接顺序'**
  String get dropHintConcat;

  /// No description provided for @dropMore.
  ///
  /// In zh, this message translates to:
  /// **'继续拖入文件或文件夹'**
  String get dropMore;

  /// No description provided for @statusQueued.
  ///
  /// In zh, this message translates to:
  /// **'等待'**
  String get statusQueued;

  /// No description provided for @statusRunning.
  ///
  /// In zh, this message translates to:
  /// **'进行中'**
  String get statusRunning;

  /// No description provided for @statusDone.
  ///
  /// In zh, this message translates to:
  /// **'完成'**
  String get statusDone;

  /// No description provided for @statusDoneWarn.
  ///
  /// In zh, this message translates to:
  /// **'完成（有警告）'**
  String get statusDoneWarn;

  /// No description provided for @statusFailed.
  ///
  /// In zh, this message translates to:
  /// **'失败'**
  String get statusFailed;

  /// No description provided for @statusCancelled.
  ///
  /// In zh, this message translates to:
  /// **'已停止'**
  String get statusCancelled;

  /// No description provided for @outputDir.
  ///
  /// In zh, this message translates to:
  /// **'输出目录'**
  String get outputDir;

  /// No description provided for @sameAsSource.
  ///
  /// In zh, this message translates to:
  /// **'源目录'**
  String get sameAsSource;

  /// No description provided for @browse.
  ///
  /// In zh, this message translates to:
  /// **'浏览'**
  String get browse;

  /// No description provided for @resetDir.
  ///
  /// In zh, this message translates to:
  /// **'恢复源目录'**
  String get resetDir;

  /// No description provided for @parallelJobs.
  ///
  /// In zh, this message translates to:
  /// **'并发'**
  String get parallelJobs;

  /// No description provided for @start.
  ///
  /// In zh, this message translates to:
  /// **'开始'**
  String get start;

  /// No description provided for @stop.
  ///
  /// In zh, this message translates to:
  /// **'停止'**
  String get stop;

  /// No description provided for @commandPreview.
  ///
  /// In zh, this message translates to:
  /// **'命令预览'**
  String get commandPreview;

  /// No description provided for @copyCommand.
  ///
  /// In zh, this message translates to:
  /// **'复制命令'**
  String get copyCommand;

  /// No description provided for @copied.
  ///
  /// In zh, this message translates to:
  /// **'已复制'**
  String get copied;

  /// No description provided for @extraArgs.
  ///
  /// In zh, this message translates to:
  /// **'附加参数'**
  String get extraArgs;

  /// No description provided for @extraArgsHint.
  ///
  /// In zh, this message translates to:
  /// **'可选，直接追加到命令行末尾'**
  String get extraArgsHint;

  /// No description provided for @preset.
  ///
  /// In zh, this message translates to:
  /// **'预设'**
  String get preset;

  /// No description provided for @presetCustom.
  ///
  /// In zh, this message translates to:
  /// **'当前参数'**
  String get presetCustom;

  /// No description provided for @savePreset.
  ///
  /// In zh, this message translates to:
  /// **'存为预设'**
  String get savePreset;

  /// No description provided for @presetName.
  ///
  /// In zh, this message translates to:
  /// **'预设名称'**
  String get presetName;

  /// No description provided for @deletePreset.
  ///
  /// In zh, this message translates to:
  /// **'删除预设'**
  String get deletePreset;

  /// No description provided for @codec.
  ///
  /// In zh, this message translates to:
  /// **'编码'**
  String get codec;

  /// No description provided for @aacBackend.
  ///
  /// In zh, this message translates to:
  /// **'AAC 引擎'**
  String get aacBackend;

  /// No description provided for @backendFfmpeg.
  ///
  /// In zh, this message translates to:
  /// **'FFmpeg'**
  String get backendFfmpeg;

  /// No description provided for @backendQaac.
  ///
  /// In zh, this message translates to:
  /// **'qaac (Apple)'**
  String get backendQaac;

  /// No description provided for @backendAudioToolbox.
  ///
  /// In zh, this message translates to:
  /// **'AudioToolbox'**
  String get backendAudioToolbox;

  /// No description provided for @qaacUnavailableHint.
  ///
  /// In zh, this message translates to:
  /// **'未检测到 qaac64.exe，请在设置中指定目录'**
  String get qaacUnavailableHint;

  /// No description provided for @qaacPipeHint.
  ///
  /// In zh, this message translates to:
  /// **'非原生格式将通过 FFmpeg 管道解码后送入 qaac'**
  String get qaacPipeHint;

  /// No description provided for @qaacMode.
  ///
  /// In zh, this message translates to:
  /// **'码率模式'**
  String get qaacMode;

  /// No description provided for @qaacTvbr.
  ///
  /// In zh, this message translates to:
  /// **'TVBR'**
  String get qaacTvbr;

  /// No description provided for @qaacCvbr.
  ///
  /// In zh, this message translates to:
  /// **'CVBR'**
  String get qaacCvbr;

  /// No description provided for @qaacCbr.
  ///
  /// In zh, this message translates to:
  /// **'CBR'**
  String get qaacCbr;

  /// No description provided for @qaacAbr.
  ///
  /// In zh, this message translates to:
  /// **'ABR'**
  String get qaacAbr;

  /// No description provided for @qaacHe.
  ///
  /// In zh, this message translates to:
  /// **'HE-AAC'**
  String get qaacHe;

  /// No description provided for @qaacQuality.
  ///
  /// In zh, this message translates to:
  /// **'TVBR 品质'**
  String get qaacQuality;

  /// No description provided for @qaacHighestBitrate.
  ///
  /// In zh, this message translates to:
  /// **'由编码器自动选择最高码率'**
  String get qaacHighestBitrate;

  /// No description provided for @qaacAdvanced.
  ///
  /// In zh, this message translates to:
  /// **'qaac 高级参数'**
  String get qaacAdvanced;

  /// No description provided for @qaacCopyArtwork.
  ///
  /// In zh, this message translates to:
  /// **'复制封面'**
  String get qaacCopyArtwork;

  /// No description provided for @qaacSmartPadding.
  ///
  /// In zh, this message translates to:
  /// **'无缝播放填充'**
  String get qaacSmartPadding;

  /// No description provided for @qaacThreading.
  ///
  /// In zh, this message translates to:
  /// **'多线程编码'**
  String get qaacThreading;

  /// No description provided for @qaacNice.
  ///
  /// In zh, this message translates to:
  /// **'低优先级运行'**
  String get qaacNice;

  /// No description provided for @qaacVerbose.
  ///
  /// In zh, this message translates to:
  /// **'详细日志'**
  String get qaacVerbose;

  /// No description provided for @qaacNormalize.
  ///
  /// In zh, this message translates to:
  /// **'音量归一化 (-N)'**
  String get qaacNormalize;

  /// No description provided for @qaacLimiter.
  ///
  /// In zh, this message translates to:
  /// **'峰值限制器 (--limiter)'**
  String get qaacLimiter;

  /// No description provided for @qaacLowpass.
  ///
  /// In zh, this message translates to:
  /// **'低通滤波 (Hz)'**
  String get qaacLowpass;

  /// No description provided for @qaacGain.
  ///
  /// In zh, this message translates to:
  /// **'增益 (dB)'**
  String get qaacGain;

  /// No description provided for @qaacDrc.
  ///
  /// In zh, this message translates to:
  /// **'动态压缩 DRC'**
  String get qaacDrc;

  /// No description provided for @qaacDrcHint.
  ///
  /// In zh, this message translates to:
  /// **'阈值:压缩比:膝部:起音:释放'**
  String get qaacDrcHint;

  /// No description provided for @sampleRate.
  ///
  /// In zh, this message translates to:
  /// **'采样率'**
  String get sampleRate;

  /// No description provided for @keepOriginal.
  ///
  /// In zh, this message translates to:
  /// **'保持原样'**
  String get keepOriginal;

  /// No description provided for @autoSelect.
  ///
  /// In zh, this message translates to:
  /// **'自动'**
  String get autoSelect;

  /// No description provided for @copyMetadata.
  ///
  /// In zh, this message translates to:
  /// **'保留元数据'**
  String get copyMetadata;

  /// No description provided for @bitDepth.
  ///
  /// In zh, this message translates to:
  /// **'位深'**
  String get bitDepth;

  /// No description provided for @flacCompression.
  ///
  /// In zh, this message translates to:
  /// **'压缩等级'**
  String get flacCompression;

  /// No description provided for @bitrateMode.
  ///
  /// In zh, this message translates to:
  /// **'码率控制'**
  String get bitrateMode;

  /// No description provided for @modeCbr.
  ///
  /// In zh, this message translates to:
  /// **'CBR'**
  String get modeCbr;

  /// No description provided for @modeVbr.
  ///
  /// In zh, this message translates to:
  /// **'VBR'**
  String get modeVbr;

  /// No description provided for @modeAbr.
  ///
  /// In zh, this message translates to:
  /// **'ABR'**
  String get modeAbr;

  /// No description provided for @modeCrf.
  ///
  /// In zh, this message translates to:
  /// **'CRF'**
  String get modeCrf;

  /// No description provided for @bitrate.
  ///
  /// In zh, this message translates to:
  /// **'码率'**
  String get bitrate;

  /// No description provided for @maxBitrate.
  ///
  /// In zh, this message translates to:
  /// **'最大码率'**
  String get maxBitrate;

  /// No description provided for @vbrQuality.
  ///
  /// In zh, this message translates to:
  /// **'质量'**
  String get vbrQuality;

  /// No description provided for @coverNotSupported.
  ///
  /// In zh, this message translates to:
  /// **'该容器不支持内嵌封面，输出时将省略封面'**
  String get coverNotSupported;

  /// No description provided for @videoCodec.
  ///
  /// In zh, this message translates to:
  /// **'视频编码'**
  String get videoCodec;

  /// No description provided for @codecCopy.
  ///
  /// In zh, this message translates to:
  /// **'原样复制'**
  String get codecCopy;

  /// No description provided for @hwAccel.
  ///
  /// In zh, this message translates to:
  /// **'硬件加速'**
  String get hwAccel;

  /// No description provided for @hwEncoder.
  ///
  /// In zh, this message translates to:
  /// **'硬件编码器'**
  String get hwEncoder;

  /// No description provided for @hwNoneVerified.
  ///
  /// In zh, this message translates to:
  /// **'未检测到当前设备可用的硬件编码器'**
  String get hwNoneVerified;

  /// No description provided for @hwPreset.
  ///
  /// In zh, this message translates to:
  /// **'硬件档位'**
  String get hwPreset;

  /// No description provided for @encodePreset.
  ///
  /// In zh, this message translates to:
  /// **'编码预设'**
  String get encodePreset;

  /// No description provided for @resolution.
  ///
  /// In zh, this message translates to:
  /// **'分辨率'**
  String get resolution;

  /// No description provided for @customResolution.
  ///
  /// In zh, this message translates to:
  /// **'自定义'**
  String get customResolution;

  /// No description provided for @customWidth.
  ///
  /// In zh, this message translates to:
  /// **'宽'**
  String get customWidth;

  /// No description provided for @customHeight.
  ///
  /// In zh, this message translates to:
  /// **'高'**
  String get customHeight;

  /// No description provided for @crfQuality.
  ///
  /// In zh, this message translates to:
  /// **'质量 (CRF)'**
  String get crfQuality;

  /// No description provided for @vtQuality.
  ///
  /// In zh, this message translates to:
  /// **'质量 (VideoToolbox)'**
  String get vtQuality;

  /// No description provided for @frameRate.
  ///
  /// In zh, this message translates to:
  /// **'帧率'**
  String get frameRate;

  /// No description provided for @audioTrack.
  ///
  /// In zh, this message translates to:
  /// **'音轨'**
  String get audioTrack;

  /// No description provided for @trackKeep.
  ///
  /// In zh, this message translates to:
  /// **'原样复制'**
  String get trackKeep;

  /// No description provided for @trackAac.
  ///
  /// In zh, this message translates to:
  /// **'转 AAC'**
  String get trackAac;

  /// No description provided for @trackMp3.
  ///
  /// In zh, this message translates to:
  /// **'转 MP3'**
  String get trackMp3;

  /// No description provided for @trackOpus.
  ///
  /// In zh, this message translates to:
  /// **'转 Opus'**
  String get trackOpus;

  /// No description provided for @trackNone.
  ///
  /// In zh, this message translates to:
  /// **'移除音轨'**
  String get trackNone;

  /// No description provided for @audioBitrate.
  ///
  /// In zh, this message translates to:
  /// **'音频码率'**
  String get audioBitrate;

  /// No description provided for @pixCompat.
  ///
  /// In zh, this message translates to:
  /// **'yuv420p 兼容格式'**
  String get pixCompat;

  /// No description provided for @muxVideoTrack.
  ///
  /// In zh, this message translates to:
  /// **'视频轨'**
  String get muxVideoTrack;

  /// No description provided for @muxAudioTracks.
  ///
  /// In zh, this message translates to:
  /// **'追加音轨'**
  String get muxAudioTracks;

  /// No description provided for @muxSubTracks.
  ///
  /// In zh, this message translates to:
  /// **'外挂字幕'**
  String get muxSubTracks;

  /// No description provided for @selectFile.
  ///
  /// In zh, this message translates to:
  /// **'选择文件'**
  String get selectFile;

  /// No description provided for @addTrack.
  ///
  /// In zh, this message translates to:
  /// **'添加'**
  String get addTrack;

  /// No description provided for @container.
  ///
  /// In zh, this message translates to:
  /// **'封装容器'**
  String get container;

  /// No description provided for @keepOrigAudio.
  ///
  /// In zh, this message translates to:
  /// **'保留原视频音轨'**
  String get keepOrigAudio;

  /// No description provided for @shortest.
  ///
  /// In zh, this message translates to:
  /// **'按最短轨道截断 (-shortest)'**
  String get shortest;

  /// No description provided for @muxEmptyVideo.
  ///
  /// In zh, this message translates to:
  /// **'请选择主视频文件'**
  String get muxEmptyVideo;

  /// No description provided for @muxOptional.
  ///
  /// In zh, this message translates to:
  /// **'可选'**
  String get muxOptional;

  /// No description provided for @concatKindVideo.
  ///
  /// In zh, this message translates to:
  /// **'视频'**
  String get concatKindVideo;

  /// No description provided for @concatKindAudio.
  ///
  /// In zh, this message translates to:
  /// **'音频'**
  String get concatKindAudio;

  /// No description provided for @concatContainer.
  ///
  /// In zh, this message translates to:
  /// **'输出容器'**
  String get concatContainer;

  /// No description provided for @concatReencode.
  ///
  /// In zh, this message translates to:
  /// **'重编码拼接'**
  String get concatReencode;

  /// No description provided for @concatReencodeHint.
  ///
  /// In zh, this message translates to:
  /// **'片段编码或分辨率不一致时开启'**
  String get concatReencodeHint;

  /// No description provided for @engineReady.
  ///
  /// In zh, this message translates to:
  /// **'引擎就绪'**
  String get engineReady;

  /// No description provided for @engineMissing.
  ///
  /// In zh, this message translates to:
  /// **'未找到 FFmpeg'**
  String get engineMissing;

  /// No description provided for @engines.
  ///
  /// In zh, this message translates to:
  /// **'引擎'**
  String get engines;

  /// No description provided for @ffmpegEngine.
  ///
  /// In zh, this message translates to:
  /// **'FFmpeg'**
  String get ffmpegEngine;

  /// No description provided for @qaacEngine.
  ///
  /// In zh, this message translates to:
  /// **'qaac (Windows)'**
  String get qaacEngine;

  /// No description provided for @detecting.
  ///
  /// In zh, this message translates to:
  /// **'检测中…'**
  String get detecting;

  /// No description provided for @available.
  ///
  /// In zh, this message translates to:
  /// **'可用'**
  String get available;

  /// No description provided for @unavailable.
  ///
  /// In zh, this message translates to:
  /// **'不可用'**
  String get unavailable;

  /// No description provided for @manualDir.
  ///
  /// In zh, this message translates to:
  /// **'手动指定目录'**
  String get manualDir;

  /// No description provided for @manualDirHint.
  ///
  /// In zh, this message translates to:
  /// **'留空则自动查找'**
  String get manualDirHint;

  /// No description provided for @restoreAuto.
  ///
  /// In zh, this message translates to:
  /// **'自动查找'**
  String get restoreAuto;

  /// No description provided for @restoreDefault.
  ///
  /// In zh, this message translates to:
  /// **'恢复默认'**
  String get restoreDefault;

  /// No description provided for @back.
  ///
  /// In zh, this message translates to:
  /// **'返回'**
  String get back;

  /// No description provided for @recheck.
  ///
  /// In zh, this message translates to:
  /// **'重新检测'**
  String get recheck;

  /// No description provided for @appearance.
  ///
  /// In zh, this message translates to:
  /// **'外观'**
  String get appearance;

  /// No description provided for @themeMode.
  ///
  /// In zh, this message translates to:
  /// **'明暗模式'**
  String get themeMode;

  /// No description provided for @themeSystem.
  ///
  /// In zh, this message translates to:
  /// **'跟随系统'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In zh, this message translates to:
  /// **'浅色'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In zh, this message translates to:
  /// **'深色'**
  String get themeDark;

  /// No description provided for @accentColor.
  ///
  /// In zh, this message translates to:
  /// **'强调色'**
  String get accentColor;

  /// No description provided for @fromWallpaper.
  ///
  /// In zh, this message translates to:
  /// **'从壁纸取色'**
  String get fromWallpaper;

  /// No description provided for @extracting.
  ///
  /// In zh, this message translates to:
  /// **'取色中…'**
  String get extracting;

  /// No description provided for @wallpaperOnlyWindows.
  ///
  /// In zh, this message translates to:
  /// **'仅 Windows 支持壁纸取色'**
  String get wallpaperOnlyWindows;

  /// No description provided for @wallpaperFailed.
  ///
  /// In zh, this message translates to:
  /// **'取色失败，已保留当前配色'**
  String get wallpaperFailed;

  /// No description provided for @customColor.
  ///
  /// In zh, this message translates to:
  /// **'自定义颜色'**
  String get customColor;

  /// No description provided for @settings.
  ///
  /// In zh, this message translates to:
  /// **'设置'**
  String get settings;

  /// No description provided for @language.
  ///
  /// In zh, this message translates to:
  /// **'语言'**
  String get language;

  /// No description provided for @about.
  ///
  /// In zh, this message translates to:
  /// **'关于'**
  String get about;

  /// No description provided for @copyrightLine.
  ///
  /// In zh, this message translates to:
  /// **'Copyright © 2026 @FyodorUshakov'**
  String get copyrightLine;

  /// No description provided for @licenseNote.
  ///
  /// In zh, this message translates to:
  /// **'本项目采用 MIT + NO CLAUDE (MITNC-1.0) 协议发布。FFmpeg 与 qaac 均作为外部程序调用，分别遵循其原有许可协议。'**
  String get licenseNote;

  /// No description provided for @cancel.
  ///
  /// In zh, this message translates to:
  /// **'取消'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In zh, this message translates to:
  /// **'保存'**
  String get save;

  /// No description provided for @close.
  ///
  /// In zh, this message translates to:
  /// **'关闭'**
  String get close;

  /// No description provided for @clearLog.
  ///
  /// In zh, this message translates to:
  /// **'清空'**
  String get clearLog;

  /// No description provided for @copyLog.
  ///
  /// In zh, this message translates to:
  /// **'复制'**
  String get copyLog;

  /// No description provided for @noLog.
  ///
  /// In zh, this message translates to:
  /// **'暂无输出'**
  String get noLog;

  /// No description provided for @expandSidebar.
  ///
  /// In zh, this message translates to:
  /// **'展开侧栏'**
  String get expandSidebar;

  /// No description provided for @collapseSidebar.
  ///
  /// In zh, this message translates to:
  /// **'收起侧栏'**
  String get collapseSidebar;

  /// No description provided for @showLog.
  ///
  /// In zh, this message translates to:
  /// **'日志'**
  String get showLog;

  /// No description provided for @logStarted.
  ///
  /// In zh, this message translates to:
  /// **'开始处理：{n} 项'**
  String logStarted(int n);

  /// No description provided for @logDoneAll.
  ///
  /// In zh, this message translates to:
  /// **'完成：{ok} 成功，{fail} 失败'**
  String logDoneAll(int ok, int fail);

  /// No description provided for @logStopped.
  ///
  /// In zh, this message translates to:
  /// **'已停止，完成 {n} 项'**
  String logStopped(int n);

  /// No description provided for @logTailWatermark.
  ///
  /// In zh, this message translates to:
  /// **'输出完整；已忽略 FLAC 尾部附加数据（常见于网易云下载）'**
  String get logTailWatermark;

  /// No description provided for @logDecodeWarn.
  ///
  /// In zh, this message translates to:
  /// **'存在解码警告，建议确认源文件是否完整'**
  String get logDecodeWarn;

  /// No description provided for @statusReady.
  ///
  /// In zh, this message translates to:
  /// **'就绪'**
  String get statusReady;

  /// No description provided for @qaacOptionalUnconfigured.
  ///
  /// In zh, this message translates to:
  /// **'未配置（可选）'**
  String get qaacOptionalUnconfigured;

  /// No description provided for @qaacMissingRuntime.
  ///
  /// In zh, this message translates to:
  /// **'缺少 Apple CoreAudio 运行库'**
  String get qaacMissingRuntime;

  /// No description provided for @dropReleaseAdd.
  ///
  /// In zh, this message translates to:
  /// **'松开鼠标以添加到队列'**
  String get dropReleaseAdd;

  /// No description provided for @dropReleaseAppend.
  ///
  /// In zh, this message translates to:
  /// **'松开鼠标以追加文件'**
  String get dropReleaseAppend;

  /// No description provided for @dropAddedCount.
  ///
  /// In zh, this message translates to:
  /// **'已添加 {n} 个文件'**
  String dropAddedCount(int n);

  /// No description provided for @dropAddedWithSkipped.
  ///
  /// In zh, this message translates to:
  /// **'已添加 {added} 个文件（跳过 {skipped} 个）'**
  String dropAddedWithSkipped(int added, int skipped);

  /// No description provided for @dropNoSupported.
  ///
  /// In zh, this message translates to:
  /// **'未找到当前模式支持的文件格式'**
  String get dropNoSupported;

  /// No description provided for @exitConfirmTitle.
  ///
  /// In zh, this message translates to:
  /// **'正在处理任务'**
  String get exitConfirmTitle;

  /// No description provided for @exitConfirmBody.
  ///
  /// In zh, this message translates to:
  /// **'当前仍有任务正在运行，确定要中止并退出吗？'**
  String get exitConfirmBody;

  /// No description provided for @exitConfirmAction.
  ///
  /// In zh, this message translates to:
  /// **'中止并退出'**
  String get exitConfirmAction;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ja', 'ko', 'ru', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when language+country codes are specified.
  switch (locale.languageCode) {
    case 'zh':
      {
        switch (locale.countryCode) {
          case 'TW':
            return AppLocalizationsZhTw();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ja':
      return AppLocalizationsJa();
    case 'ko':
      return AppLocalizationsKo();
    case 'ru':
      return AppLocalizationsRu();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
