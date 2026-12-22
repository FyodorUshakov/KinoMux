// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appName => 'KinoMux';

  @override
  String get modeAudio => '音频';

  @override
  String get modeVideo => '视频';

  @override
  String get modeMux => '封装';

  @override
  String get modeConcat => '拼接';

  @override
  String get panelQueue => '队列';

  @override
  String get panelOptions => '参数';

  @override
  String get panelLog => '日志';

  @override
  String itemCount(int n) {
    return '$n 项';
  }

  @override
  String get addFiles => '添加文件';

  @override
  String get addFolder => '添加文件夹';

  @override
  String get clearQueue => '清空';

  @override
  String get retryFailed => '重试失败';

  @override
  String get revealInFolder => '打开所在目录';

  @override
  String get remove => '移除';

  @override
  String get dropHintAudio => '拖入音频或视频文件，或点击上方按钮添加';

  @override
  String get dropHintVideo => '拖入视频文件，或点击上方按钮添加';

  @override
  String get dropHintConcat => '拖入至少 2 个文件，可拖动调整拼接顺序';

  @override
  String get dropMore => '继续拖入文件或文件夹';

  @override
  String get statusQueued => '等待';

  @override
  String get statusRunning => '进行中';

  @override
  String get statusDone => '完成';

  @override
  String get statusDoneWarn => '完成（有警告）';

  @override
  String get statusFailed => '失败';

  @override
  String get statusCancelled => '已停止';

  @override
  String get outputDir => '输出目录';

  @override
  String get sameAsSource => '源目录';

  @override
  String get browse => '浏览';

  @override
  String get resetDir => '恢复源目录';

  @override
  String get parallelJobs => '并发';

  @override
  String get start => '开始';

  @override
  String get stop => '停止';

  @override
  String get commandPreview => '命令预览';

  @override
  String get copyCommand => '复制命令';

  @override
  String get copied => '已复制';

  @override
  String get extraArgs => '附加参数';

  @override
  String get extraArgsHint => '可选，直接追加到命令行末尾';

  @override
  String get preset => '预设';

  @override
  String get presetCustom => '当前参数';

  @override
  String get savePreset => '存为预设';

  @override
  String get presetName => '预设名称';

  @override
  String get deletePreset => '删除预设';

  @override
  String get codec => '编码';

  @override
  String get aacBackend => 'AAC 引擎';

  @override
  String get backendFfmpeg => 'FFmpeg';

  @override
  String get backendQaac => 'qaac (Apple)';

  @override
  String get backendAudioToolbox => 'AudioToolbox';

  @override
  String get qaacUnavailableHint => '未检测到 qaac64.exe，请在设置中指定目录';

  @override
  String get qaacPipeHint => '非原生格式将通过 FFmpeg 管道解码后送入 qaac';

  @override
  String get qaacMode => '码率模式';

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
  String get qaacQuality => 'TVBR 品质';

  @override
  String get qaacHighestBitrate => '由编码器自动选择最高码率';

  @override
  String get qaacAdvanced => 'qaac 高级参数';

  @override
  String get qaacCopyArtwork => '复制封面';

  @override
  String get qaacSmartPadding => '无缝播放填充';

  @override
  String get qaacThreading => '多线程编码';

  @override
  String get qaacNice => '低优先级运行';

  @override
  String get qaacVerbose => '详细日志';

  @override
  String get qaacNormalize => '音量归一化 (-N)';

  @override
  String get qaacLimiter => '峰值限制器 (--limiter)';

  @override
  String get qaacLowpass => '低通滤波 (Hz)';

  @override
  String get qaacGain => '增益 (dB)';

  @override
  String get qaacDrc => '动态压缩 DRC';

  @override
  String get qaacDrcHint => '阈值:压缩比:膝部:起音:释放';

  @override
  String get sampleRate => '采样率';

  @override
  String get keepOriginal => '保持原样';

  @override
  String get autoSelect => '自动';

  @override
  String get copyMetadata => '保留元数据';

  @override
  String get bitDepth => '位深';

  @override
  String get flacCompression => '压缩等级';

  @override
  String get bitrateMode => '码率控制';

  @override
  String get modeCbr => 'CBR';

  @override
  String get modeVbr => 'VBR';

  @override
  String get modeAbr => 'ABR';

  @override
  String get modeCrf => 'CRF';

  @override
  String get bitrate => '码率';

  @override
  String get maxBitrate => '最大码率';

  @override
  String get vbrQuality => '质量';

  @override
  String get coverNotSupported => '该容器不支持内嵌封面，输出时将省略封面';

  @override
  String get videoCodec => '视频编码';

  @override
  String get codecCopy => '原样复制';

  @override
  String get hwAccel => '硬件加速';

  @override
  String get hwEncoder => '硬件编码器';

  @override
  String get hwNoneVerified => '未检测到当前设备可用的硬件编码器';

  @override
  String get hwPreset => '硬件档位';

  @override
  String get encodePreset => '编码预设';

  @override
  String get resolution => '分辨率';

  @override
  String get customResolution => '自定义';

  @override
  String get customWidth => '宽';

  @override
  String get customHeight => '高';

  @override
  String get crfQuality => '质量 (CRF)';

  @override
  String get vtQuality => '质量 (VideoToolbox)';

  @override
  String get frameRate => '帧率';

  @override
  String get audioTrack => '音轨';

  @override
  String get trackKeep => '原样复制';

  @override
  String get trackAac => '转 AAC';

  @override
  String get trackMp3 => '转 MP3';

  @override
  String get trackOpus => '转 Opus';

  @override
  String get trackNone => '移除音轨';

  @override
  String get audioBitrate => '音频码率';

  @override
  String get pixCompat => 'yuv420p 兼容格式';

  @override
  String get muxVideoTrack => '视频轨';

  @override
  String get muxAudioTracks => '追加音轨';

  @override
  String get muxSubTracks => '外挂字幕';

  @override
  String get selectFile => '选择文件';

  @override
  String get addTrack => '添加';

  @override
  String get container => '封装容器';

  @override
  String get keepOrigAudio => '保留原视频音轨';

  @override
  String get shortest => '按最短轨道截断 (-shortest)';

  @override
  String get muxEmptyVideo => '请选择主视频文件';

  @override
  String get muxOptional => '可选';

  @override
  String get concatKindVideo => '视频';

  @override
  String get concatKindAudio => '音频';

  @override
  String get concatContainer => '输出容器';

  @override
  String get concatReencode => '重编码拼接';

  @override
  String get concatReencodeHint => '片段编码或分辨率不一致时开启';

  @override
  String get engineReady => '引擎就绪';

  @override
  String get engineMissing => '未找到 FFmpeg';

  @override
  String get engines => '引擎';

  @override
  String get ffmpegEngine => 'FFmpeg';

  @override
  String get qaacEngine => 'qaac (Windows)';

  @override
  String get detecting => '检测中…';

  @override
  String get available => '可用';

  @override
  String get unavailable => '不可用';

  @override
  String get manualDir => '手动指定目录';

  @override
  String get manualDirHint => '留空则自动查找';

  @override
  String get restoreAuto => '自动查找';

  @override
  String get restoreDefault => '恢复默认';

  @override
  String get back => '返回';

  @override
  String get recheck => '重新检测';

  @override
  String get appearance => '外观';

  @override
  String get themeMode => '明暗模式';

  @override
  String get themeSystem => '跟随系统';

  @override
  String get themeLight => '浅色';

  @override
  String get themeDark => '深色';

  @override
  String get accentColor => '强调色';

  @override
  String get fromWallpaper => '从壁纸取色';

  @override
  String get extracting => '取色中…';

  @override
  String get wallpaperOnlyWindows => '仅 Windows 支持壁纸取色';

  @override
  String get wallpaperFailed => '取色失败，已保留当前配色';

  @override
  String get customColor => '自定义颜色';

  @override
  String get settings => '设置';

  @override
  String get language => '语言';

  @override
  String get about => '关于';

  @override
  String get copyrightLine => 'Copyright © 2026 @FyodorUshakov';

  @override
  String get licenseNote =>
      '本项目采用 MIT + NO CLAUDE (MITNC-1.0) 协议发布。FFmpeg 与 qaac 均作为外部程序调用，分别遵循其原有许可协议。';

  @override
  String get cancel => '取消';

  @override
  String get save => '保存';

  @override
  String get close => '关闭';

  @override
  String get clearLog => '清空';

  @override
  String get copyLog => '复制';

  @override
  String get noLog => '暂无输出';

  @override
  String get expandSidebar => '展开侧栏';

  @override
  String get collapseSidebar => '收起侧栏';

  @override
  String get showLog => '日志';

  @override
  String logStarted(int n) {
    return '开始处理：$n 项';
  }

  @override
  String logDoneAll(int ok, int fail) {
    return '完成：$ok 成功，$fail 失败';
  }

  @override
  String logStopped(int n) {
    return '已停止，完成 $n 项';
  }

  @override
  String get logTailWatermark => '输出完整；已忽略 FLAC 尾部附加数据（常见于网易云下载）';

  @override
  String get logDecodeWarn => '存在解码警告，建议确认源文件是否完整';

  @override
  String get statusReady => '就绪';

  @override
  String get qaacOptionalUnconfigured => '未配置（可选）';

  @override
  String get qaacMissingRuntime => '缺少 Apple CoreAudio 运行库';

  @override
  String get dropReleaseAdd => '松开鼠标以添加到队列';

  @override
  String get dropReleaseAppend => '松开鼠标以追加文件';

  @override
  String dropAddedCount(int n) {
    return '已添加 $n 个文件';
  }

  @override
  String dropAddedWithSkipped(int added, int skipped) {
    return '已添加 $added 个文件（跳过 $skipped 个）';
  }

  @override
  String get dropNoSupported => '未找到当前模式支持的文件格式';

  @override
  String get exitConfirmTitle => '正在处理任务';

  @override
  String get exitConfirmBody => '当前仍有任务正在运行，确定要中止并退出吗？';

  @override
  String get exitConfirmAction => '中止并退出';
}

/// The translations for Chinese, as used in Taiwan (`zh_TW`).
class AppLocalizationsZhTw extends AppLocalizationsZh {
  AppLocalizationsZhTw() : super('zh_TW');

  @override
  String get appName => 'KinoMux';

  @override
  String get modeAudio => '音訊';

  @override
  String get modeVideo => '視訊';

  @override
  String get modeMux => '封裝';

  @override
  String get modeConcat => '拼接';

  @override
  String get panelQueue => '佇列';

  @override
  String get panelOptions => '參數';

  @override
  String get panelLog => '日誌';

  @override
  String itemCount(int n) {
    return '$n 項';
  }

  @override
  String get addFiles => '加入檔案';

  @override
  String get addFolder => '加入資料夾';

  @override
  String get clearQueue => '清空';

  @override
  String get retryFailed => '重試失敗';

  @override
  String get revealInFolder => '開啟所在資料夾';

  @override
  String get remove => '移除';

  @override
  String get dropHintAudio => '拖入音訊或視訊檔案，或點擊上方按鈕加入';

  @override
  String get dropHintVideo => '拖入視訊檔案，或點擊上方按鈕加入';

  @override
  String get dropHintConcat => '拖入至少 2 個檔案，可拖動調整拼接順序';

  @override
  String get dropMore => '繼續拖入檔案或資料夾';

  @override
  String get statusQueued => '等待';

  @override
  String get statusRunning => '處理中';

  @override
  String get statusDone => '完成';

  @override
  String get statusDoneWarn => '完成（有警告）';

  @override
  String get statusFailed => '失敗';

  @override
  String get statusCancelled => '已停止';

  @override
  String get outputDir => '輸出目錄';

  @override
  String get sameAsSource => '來源目錄';

  @override
  String get browse => '瀏覽';

  @override
  String get resetDir => '恢復來源目錄';

  @override
  String get parallelJobs => '並行';

  @override
  String get start => '開始';

  @override
  String get stop => '停止';

  @override
  String get commandPreview => '命令預覽';

  @override
  String get copyCommand => '複製命令';

  @override
  String get copied => '已複製';

  @override
  String get extraArgs => '附加參數';

  @override
  String get extraArgsHint => '選填，直接附加至命令列尾端';

  @override
  String get preset => '預設';

  @override
  String get presetCustom => '目前參數';

  @override
  String get savePreset => '存為預設';

  @override
  String get presetName => '預設名稱';

  @override
  String get deletePreset => '刪除預設';

  @override
  String get codec => '編碼';

  @override
  String get aacBackend => 'AAC 引擎';

  @override
  String get backendFfmpeg => 'FFmpeg';

  @override
  String get backendQaac => 'qaac (Apple)';

  @override
  String get backendAudioToolbox => 'AudioToolbox';

  @override
  String get qaacUnavailableHint => '未偵測到 qaac64.exe，請於設定中指定目錄';

  @override
  String get qaacPipeHint => '非原生格式將透過 FFmpeg 管線解碼後送入 qaac';

  @override
  String get qaacMode => '位元率模式';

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
  String get qaacQuality => 'TVBR 品質';

  @override
  String get qaacHighestBitrate => '由編碼器自動選擇最高位元率';

  @override
  String get qaacAdvanced => 'qaac 進階參數';

  @override
  String get qaacCopyArtwork => '複製封面';

  @override
  String get qaacSmartPadding => '無縫播放填充';

  @override
  String get qaacThreading => '多執行緒編碼';

  @override
  String get qaacNice => '低優先權執行';

  @override
  String get qaacVerbose => '詳細日誌';

  @override
  String get qaacNormalize => '音量正規化 (-N)';

  @override
  String get qaacLimiter => '峰值限制器 (--limiter)';

  @override
  String get qaacLowpass => '低通濾波 (Hz)';

  @override
  String get qaacGain => '增益 (dB)';

  @override
  String get qaacDrc => '動態壓縮 DRC';

  @override
  String get qaacDrcHint => '閾值:壓縮比:膝部:起音:釋放';

  @override
  String get sampleRate => '取樣率';

  @override
  String get keepOriginal => '保持原樣';

  @override
  String get autoSelect => '自動';

  @override
  String get copyMetadata => '保留中繼資料';

  @override
  String get bitDepth => '位元深度';

  @override
  String get flacCompression => '壓縮等級';

  @override
  String get bitrateMode => '位元率控制';

  @override
  String get modeCbr => 'CBR';

  @override
  String get modeVbr => 'VBR';

  @override
  String get modeAbr => 'ABR';

  @override
  String get modeCrf => 'CRF';

  @override
  String get bitrate => '位元率';

  @override
  String get maxBitrate => '最大位元率';

  @override
  String get vbrQuality => '品質';

  @override
  String get coverNotSupported => '此容器不支援內嵌封面，輸出時將省略封面';

  @override
  String get videoCodec => '視訊編碼';

  @override
  String get codecCopy => '原樣複製';

  @override
  String get hwAccel => '硬體加速';

  @override
  String get hwEncoder => '硬體編碼器';

  @override
  String get hwNoneVerified => '未偵測到目前裝置可用的硬體編碼器';

  @override
  String get hwPreset => '硬體檔位';

  @override
  String get encodePreset => '編碼預設';

  @override
  String get resolution => '解析度';

  @override
  String get customResolution => '自訂';

  @override
  String get customWidth => '寬';

  @override
  String get customHeight => '高';

  @override
  String get crfQuality => '品質 (CRF)';

  @override
  String get vtQuality => '品質 (VideoToolbox)';

  @override
  String get frameRate => '影格率';

  @override
  String get audioTrack => '音軌';

  @override
  String get trackKeep => '原樣複製';

  @override
  String get trackAac => '轉 AAC';

  @override
  String get trackMp3 => '轉 MP3';

  @override
  String get trackOpus => '轉 Opus';

  @override
  String get trackNone => '移除音軌';

  @override
  String get audioBitrate => '音訊位元率';

  @override
  String get pixCompat => 'yuv420p 相容格式';

  @override
  String get muxVideoTrack => '視訊軌';

  @override
  String get muxAudioTracks => '附加音軌';

  @override
  String get muxSubTracks => '外掛字幕';

  @override
  String get selectFile => '選擇檔案';

  @override
  String get addTrack => '加入';

  @override
  String get container => '封裝容器';

  @override
  String get keepOrigAudio => '保留原視訊音軌';

  @override
  String get shortest => '依最短軌道截斷 (-shortest)';

  @override
  String get muxEmptyVideo => '請選擇主視訊檔案';

  @override
  String get muxOptional => '選填';

  @override
  String get concatKindVideo => '視訊';

  @override
  String get concatKindAudio => '音訊';

  @override
  String get concatContainer => '輸出容器';

  @override
  String get concatReencode => '重編碼拼接';

  @override
  String get concatReencodeHint => '片段編碼或解析度不一致時開啟';

  @override
  String get engineReady => '引擎就緒';

  @override
  String get engineMissing => '未找到 FFmpeg';

  @override
  String get engines => '引擎';

  @override
  String get ffmpegEngine => 'FFmpeg';

  @override
  String get qaacEngine => 'qaac (Windows)';

  @override
  String get detecting => '偵測中…';

  @override
  String get available => '可用';

  @override
  String get unavailable => '不可用';

  @override
  String get manualDir => '手動指定目錄';

  @override
  String get manualDirHint => '留空則自動尋找';

  @override
  String get restoreAuto => '自動尋找';

  @override
  String get restoreDefault => '恢復預設';

  @override
  String get back => '返回';

  @override
  String get recheck => '重新偵測';

  @override
  String get appearance => '外觀';

  @override
  String get themeMode => '明暗模式';

  @override
  String get themeSystem => '跟隨系統';

  @override
  String get themeLight => '淺色';

  @override
  String get themeDark => '深色';

  @override
  String get accentColor => '強調色';

  @override
  String get fromWallpaper => '從桌布取色';

  @override
  String get extracting => '取色中…';

  @override
  String get wallpaperOnlyWindows => '僅 Windows 支援桌布取色';

  @override
  String get wallpaperFailed => '取色失敗，已保留目前配色';

  @override
  String get customColor => '自訂顏色';

  @override
  String get settings => '設定';

  @override
  String get language => '語言';

  @override
  String get about => '關於';

  @override
  String get copyrightLine => 'Copyright © 2026 @FyodorUshakov';

  @override
  String get licenseNote =>
      '本專案採用 MIT + NO CLAUDE (MITNC-1.0) 協議發布。FFmpeg 與 qaac 均作為外部程式呼叫，分別遵循其原有授權協議。';

  @override
  String get cancel => '取消';

  @override
  String get save => '儲存';

  @override
  String get close => '關閉';

  @override
  String get clearLog => '清空';

  @override
  String get copyLog => '複製';

  @override
  String get noLog => '暫無輸出';

  @override
  String get expandSidebar => '展開側欄';

  @override
  String get collapseSidebar => '收合側欄';

  @override
  String get showLog => '日誌';

  @override
  String logStarted(int n) {
    return '開始處理：$n 項';
  }

  @override
  String logDoneAll(int ok, int fail) {
    return '完成：$ok 成功，$fail 失敗';
  }

  @override
  String logStopped(int n) {
    return '已停止，完成 $n 項';
  }

  @override
  String get logTailWatermark => '輸出完整；已忽略 FLAC 尾部附加資料';

  @override
  String get logDecodeWarn => '存在解碼警告，建議確認來源檔案是否完整';

  @override
  String get statusReady => '就緒';

  @override
  String get qaacOptionalUnconfigured => '未設定（可選）';

  @override
  String get qaacMissingRuntime => '缺少 Apple CoreAudio 執行階段';

  @override
  String get dropReleaseAdd => '放開滑鼠以加入佇列';

  @override
  String get dropReleaseAppend => '放開滑鼠以追加檔案';

  @override
  String dropAddedCount(int n) {
    return '已加入 $n 個檔案';
  }

  @override
  String dropAddedWithSkipped(int added, int skipped) {
    return '已加入 $added 個檔案（略過 $skipped 個）';
  }

  @override
  String get dropNoSupported => '未找到目前模式支援的檔案格式';

  @override
  String get exitConfirmTitle => '正在處理任務';

  @override
  String get exitConfirmBody => '目前仍有任務正在執行，確定要中止並離開嗎？';

  @override
  String get exitConfirmAction => '中止並離開';
}
