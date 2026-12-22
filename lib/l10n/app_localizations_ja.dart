// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get appName => 'KinoMux';

  @override
  String get modeAudio => '音声';

  @override
  String get modeVideo => '動画';

  @override
  String get modeMux => '多重化';

  @override
  String get modeConcat => '結合';

  @override
  String get panelQueue => 'キュー';

  @override
  String get panelOptions => '設定';

  @override
  String get panelLog => 'ログ';

  @override
  String itemCount(int n) {
    return '$n 件';
  }

  @override
  String get addFiles => 'ファイル追加';

  @override
  String get addFolder => 'フォルダ追加';

  @override
  String get clearQueue => 'クリア';

  @override
  String get retryFailed => '失敗を再試行';

  @override
  String get revealInFolder => 'フォルダを開く';

  @override
  String get remove => '削除';

  @override
  String get dropHintAudio => '音声・動画ファイルをドロップ、または上から追加';

  @override
  String get dropHintVideo => '動画ファイルをドロップ、または上から追加';

  @override
  String get dropHintConcat => '2 つ以上のファイルをドロップし、ドラッグで並べ替え';

  @override
  String get dropMore => 'ファイルやフォルダを追加ドロップ';

  @override
  String get statusQueued => '待機';

  @override
  String get statusRunning => '処理中';

  @override
  String get statusDone => '完了';

  @override
  String get statusDoneWarn => '完了（警告）';

  @override
  String get statusFailed => '失敗';

  @override
  String get statusCancelled => '停止';

  @override
  String get outputDir => '出力先';

  @override
  String get sameAsSource => '元と同じフォルダ';

  @override
  String get browse => '参照';

  @override
  String get resetDir => '元フォルダに戻す';

  @override
  String get parallelJobs => '並列';

  @override
  String get start => '開始';

  @override
  String get stop => '停止';

  @override
  String get commandPreview => 'コマンド';

  @override
  String get copyCommand => 'コマンドをコピー';

  @override
  String get copied => 'コピーしました';

  @override
  String get extraArgs => '追加引数';

  @override
  String get extraArgsHint => '任意のオプションを末尾に追加';

  @override
  String get preset => 'プリセット';

  @override
  String get presetCustom => '現在の設定';

  @override
  String get savePreset => 'プリセット保存';

  @override
  String get presetName => 'プリセット名';

  @override
  String get deletePreset => '削除';

  @override
  String get codec => 'コーデック';

  @override
  String get aacBackend => 'AAC エンコーダ';

  @override
  String get backendFfmpeg => 'FFmpeg';

  @override
  String get backendQaac => 'qaac (Apple)';

  @override
  String get backendAudioToolbox => 'AudioToolbox';

  @override
  String get qaacUnavailableHint => 'qaac64.exe が見つかりません。設定でパスを指定してください';

  @override
  String get qaacPipeHint => '非ネイティブ形式は FFmpeg の WAV パイプ経由で qaac へ渡されます';

  @override
  String get qaacMode => 'レート制御';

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
  String get qaacHighestBitrate => 'エンコーダ任せの最高ビットレート';

  @override
  String get qaacAdvanced => 'qaac 詳細';

  @override
  String get qaacCopyArtwork => 'アートワーク複製';

  @override
  String get qaacSmartPadding => 'ギャップレス再生パディング';

  @override
  String get qaacThreading => 'マルチスレッド';

  @override
  String get qaacNice => '低優先度で実行';

  @override
  String get qaacVerbose => '詳細ログ';

  @override
  String get qaacNormalize => 'ノーマライズ (-N)';

  @override
  String get qaacLimiter => 'リミッター (--limiter)';

  @override
  String get qaacLowpass => 'ローパス (Hz)';

  @override
  String get qaacGain => 'ゲイン (dB)';

  @override
  String get qaacDrc => 'DRC';

  @override
  String get qaacDrcHint => 'しきい値:比率:ニー:アタック:リリース';

  @override
  String get sampleRate => 'サンプルレート';

  @override
  String get keepOriginal => '元のまま';

  @override
  String get autoSelect => '自動';

  @override
  String get copyMetadata => 'メタデータ保持';

  @override
  String get bitDepth => 'ビット深度';

  @override
  String get flacCompression => '圧縮レベル';

  @override
  String get bitrateMode => 'レート制御';

  @override
  String get modeCbr => 'CBR';

  @override
  String get modeVbr => 'VBR';

  @override
  String get modeAbr => 'ABR';

  @override
  String get modeCrf => 'CRF';

  @override
  String get bitrate => 'ビットレート';

  @override
  String get maxBitrate => '最大ビットレート';

  @override
  String get vbrQuality => '品質';

  @override
  String get coverNotSupported => 'このコンテナはカバー画像に非対応のため省略されます';

  @override
  String get videoCodec => '動画コーデック';

  @override
  String get codecCopy => 'ストリームコピー';

  @override
  String get hwAccel => 'ハードウェア支援';

  @override
  String get hwEncoder => 'GPU エンコーダ';

  @override
  String get hwNoneVerified => '利用可能なハードウェアエンコーダが見つかりません';

  @override
  String get hwPreset => 'HW プリセット';

  @override
  String get encodePreset => 'プリセット';

  @override
  String get resolution => '解像度';

  @override
  String get customResolution => 'カスタム';

  @override
  String get customWidth => '幅';

  @override
  String get customHeight => '高さ';

  @override
  String get crfQuality => '品質 (CRF)';

  @override
  String get vtQuality => '品質 (VideoToolbox)';

  @override
  String get frameRate => 'フレームレート';

  @override
  String get audioTrack => '音声トラック';

  @override
  String get trackKeep => 'コピー';

  @override
  String get trackAac => 'AAC';

  @override
  String get trackMp3 => 'MP3';

  @override
  String get trackOpus => 'Opus';

  @override
  String get trackNone => '削除';

  @override
  String get audioBitrate => '音声ビットレート';

  @override
  String get pixCompat => 'yuv420p 互換';

  @override
  String get muxVideoTrack => '映像';

  @override
  String get muxAudioTracks => '音声トラック';

  @override
  String get muxSubTracks => '字幕';

  @override
  String get selectFile => '選択';

  @override
  String get addTrack => '追加';

  @override
  String get container => 'コンテナ';

  @override
  String get keepOrigAudio => '元の音声トラックを保持';

  @override
  String get shortest => '最短トラックに合わせる (-shortest)';

  @override
  String get muxEmptyVideo => '映像ファイルを選択';

  @override
  String get muxOptional => '任意';

  @override
  String get concatKindVideo => '動画';

  @override
  String get concatKindAudio => '音声';

  @override
  String get concatContainer => 'コンテナ';

  @override
  String get concatReencode => '再エンコード結合';

  @override
  String get concatReencodeHint => 'コーデックや解像度が異なる場合に有効化';

  @override
  String get engineReady => '準備完了';

  @override
  String get engineMissing => 'FFmpeg 未検出';

  @override
  String get engines => 'エンジン';

  @override
  String get ffmpegEngine => 'FFmpeg';

  @override
  String get qaacEngine => 'qaac (Windows)';

  @override
  String get detecting => '検出中…';

  @override
  String get available => '利用可能';

  @override
  String get unavailable => '未検出';

  @override
  String get manualDir => '手動ディレクトリ';

  @override
  String get manualDirHint => '空欄で自動検出';

  @override
  String get restoreAuto => '自動';

  @override
  String get restoreDefault => 'デフォルトに戻す';

  @override
  String get back => '戻る';

  @override
  String get recheck => '再検出';

  @override
  String get appearance => '外観';

  @override
  String get themeMode => 'テーマ';

  @override
  String get themeSystem => 'システム';

  @override
  String get themeLight => 'ライト';

  @override
  String get themeDark => 'ダーク';

  @override
  String get accentColor => 'アクセント';

  @override
  String get fromWallpaper => '壁紙から取得';

  @override
  String get extracting => '取得中…';

  @override
  String get wallpaperOnlyWindows => '壁紙からの配色取得は Windows のみ対応';

  @override
  String get wallpaperFailed => '壁紙から色を取得できませんでした';

  @override
  String get customColor => 'カスタム色';

  @override
  String get settings => '設定';

  @override
  String get language => '言語';

  @override
  String get about => '情報';

  @override
  String get copyrightLine => 'Copyright © 2026 @FyodorUshakov';

  @override
  String get licenseNote =>
      'MIT + NO CLAUDE (MITNC-1.0) ライセンスで公開されています。FFmpeg と qaac は外部プログラムとして呼び出され、それぞれのライセンスに従います。';

  @override
  String get cancel => 'キャンセル';

  @override
  String get save => '保存';

  @override
  String get close => '閉じる';

  @override
  String get clearLog => 'クリア';

  @override
  String get copyLog => 'コピー';

  @override
  String get noLog => 'ログはありません';

  @override
  String get expandSidebar => 'サイドバーを展開';

  @override
  String get collapseSidebar => 'サイドバーを折りたたむ';

  @override
  String get showLog => 'ログ';

  @override
  String logStarted(int n) {
    return '処理開始：$n 件';
  }

  @override
  String logDoneAll(int ok, int fail) {
    return '完了：成功 $ok / 失敗 $fail';
  }

  @override
  String logStopped(int n) {
    return '停止（$n 件完了）';
  }

  @override
  String get logTailWatermark => '出力は正常です。FLAC 末尾の付加データを無視しました';

  @override
  String get logDecodeWarn => 'デコード警告があります。元ファイルを確認してください';

  @override
  String get statusReady => '待機中';

  @override
  String get qaacOptionalUnconfigured => '未設定（任意）';

  @override
  String get qaacMissingRuntime => 'Apple CoreAudio ランタイム不足';

  @override
  String get dropReleaseAdd => 'ドロップしてキューに追加';

  @override
  String get dropReleaseAppend => 'ドロップしてファイルを追加';

  @override
  String dropAddedCount(int n) {
    return '$n 件のファイルを追加しました';
  }

  @override
  String dropAddedWithSkipped(int added, int skipped) {
    return '$added 件追加（$skipped 件スキップ）';
  }

  @override
  String get dropNoSupported => '現在のモードに対応するファイルがありません';

  @override
  String get exitConfirmTitle => '処理中のタスクがあります';

  @override
  String get exitConfirmBody => '変換処理が実行中です。すべて中止して終了しますか？';

  @override
  String get exitConfirmAction => '中止して終了';
}
