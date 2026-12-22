// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get appName => 'KinoMux';

  @override
  String get modeAudio => '오디오';

  @override
  String get modeVideo => '비디오';

  @override
  String get modeMux => '먹싱';

  @override
  String get modeConcat => '병합';

  @override
  String get panelQueue => '대기열';

  @override
  String get panelOptions => '옵션';

  @override
  String get panelLog => '로그';

  @override
  String itemCount(int n) {
    return '$n개';
  }

  @override
  String get addFiles => '파일 추가';

  @override
  String get addFolder => '폴더 추가';

  @override
  String get clearQueue => '비우기';

  @override
  String get retryFailed => '실패 재시도';

  @override
  String get revealInFolder => '폴더에서 보기';

  @override
  String get remove => '제거';

  @override
  String get dropHintAudio => '오디오 또는 비디오 파일을 놓거나 위에서 추가하세요';

  @override
  String get dropHintVideo => '비디오 파일을 놓거나 위에서 추가하세요';

  @override
  String get dropHintConcat => '파일을 2개 이상 놓고 드래그해 순서를 맞추세요';

  @override
  String get dropMore => '파일 또는 폴더를 추가로 놓으세요';

  @override
  String get statusQueued => '대기';

  @override
  String get statusRunning => '진행 중';

  @override
  String get statusDone => '완료';

  @override
  String get statusDoneWarn => '완료 (경고)';

  @override
  String get statusFailed => '실패';

  @override
  String get statusCancelled => '중지됨';

  @override
  String get outputDir => '출력 경로';

  @override
  String get sameAsSource => '원본 폴더';

  @override
  String get browse => '찾아보기';

  @override
  String get resetDir => '원본 폴더로 복원';

  @override
  String get parallelJobs => '동시 작업';

  @override
  String get start => '시작';

  @override
  String get stop => '중지';

  @override
  String get commandPreview => '명령어';

  @override
  String get copyCommand => '명령어 복사';

  @override
  String get copied => '복사됨';

  @override
  String get extraArgs => '추가 인자';

  @override
  String get extraArgsHint => '명령 끝에 추가할 옵션 (선택)';

  @override
  String get preset => '프리셋';

  @override
  String get presetCustom => '현재 설정';

  @override
  String get savePreset => '프리셋 저장';

  @override
  String get presetName => '프리셋 이름';

  @override
  String get deletePreset => '삭제';

  @override
  String get codec => '코덱';

  @override
  String get aacBackend => 'AAC 인코더';

  @override
  String get backendFfmpeg => 'FFmpeg';

  @override
  String get backendQaac => 'qaac (Apple)';

  @override
  String get backendAudioToolbox => 'AudioToolbox';

  @override
  String get qaacUnavailableHint => 'qaac64.exe를 찾지 못했습니다. 설정에서 경로를 지정하세요';

  @override
  String get qaacPipeHint => '비네이티브 형식은 FFmpeg WAV 파이프를 통해 qaac로 전달됩니다';

  @override
  String get qaacMode => '레이트 모드';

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
  String get qaacQuality => 'TVBR 품질';

  @override
  String get qaacHighestBitrate => '인코더 최대 비트레이트 사용';

  @override
  String get qaacAdvanced => 'qaac 상세 옵션';

  @override
  String get qaacCopyArtwork => '앨범 아트 복사';

  @override
  String get qaacSmartPadding => '끊김 없는 재생 패딩';

  @override
  String get qaacThreading => '멀티스레딩';

  @override
  String get qaacNice => '낮은 우선순위 실행';

  @override
  String get qaacVerbose => '상세 로그';

  @override
  String get qaacNormalize => '노멀라이즈 (-N)';

  @override
  String get qaacLimiter => '피크 리미터 (--limiter)';

  @override
  String get qaacLowpass => '로우패스 (Hz)';

  @override
  String get qaacGain => '게인 (dB)';

  @override
  String get qaacDrc => 'DRC';

  @override
  String get qaacDrcHint => '임계값:비율:니:어택:릴리스';

  @override
  String get sampleRate => '샘플레이트';

  @override
  String get keepOriginal => '원본 유지';

  @override
  String get autoSelect => '자동';

  @override
  String get copyMetadata => '메타데이터 유지';

  @override
  String get bitDepth => '비트 심도';

  @override
  String get flacCompression => '압축 단계';

  @override
  String get bitrateMode => '비트레이트 제어';

  @override
  String get modeCbr => 'CBR';

  @override
  String get modeVbr => 'VBR';

  @override
  String get modeAbr => 'ABR';

  @override
  String get modeCrf => 'CRF';

  @override
  String get bitrate => '비트레이트';

  @override
  String get maxBitrate => '최대 비트레이트';

  @override
  String get vbrQuality => '품질';

  @override
  String get coverNotSupported => '이 컨테이너는 커버 이미지를 지원하지 않아 생략됩니다';

  @override
  String get videoCodec => '비디오 코덱';

  @override
  String get codecCopy => '스트림 복사';

  @override
  String get hwAccel => '하드웨어 가속';

  @override
  String get hwEncoder => 'GPU 인코더';

  @override
  String get hwNoneVerified => '이 장치에서 사용 가능한 하드웨어 인코더가 없습니다';

  @override
  String get hwPreset => 'HW 프리셋';

  @override
  String get encodePreset => '프리셋';

  @override
  String get resolution => '해상도';

  @override
  String get customResolution => '사용자 지정';

  @override
  String get customWidth => '너비';

  @override
  String get customHeight => '높이';

  @override
  String get crfQuality => '품질 (CRF)';

  @override
  String get vtQuality => '품질 (VideoToolbox)';

  @override
  String get frameRate => '프레임레이트';

  @override
  String get audioTrack => '오디오 트랙';

  @override
  String get trackKeep => '복사';

  @override
  String get trackAac => 'AAC';

  @override
  String get trackMp3 => 'MP3';

  @override
  String get trackOpus => 'Opus';

  @override
  String get trackNone => '제거';

  @override
  String get audioBitrate => '오디오 비트레이트';

  @override
  String get pixCompat => 'yuv420p 호환';

  @override
  String get muxVideoTrack => '비디오';

  @override
  String get muxAudioTracks => '오디오 트랙';

  @override
  String get muxSubTracks => '자막';

  @override
  String get selectFile => '선택';

  @override
  String get addTrack => '추가';

  @override
  String get container => '컨테이너';

  @override
  String get keepOrigAudio => '원본 오디오 유지';

  @override
  String get shortest => '가장 짧은 트랙 기준 (-shortest)';

  @override
  String get muxEmptyVideo => '비디오 파일을 선택하세요';

  @override
  String get muxOptional => '선택';

  @override
  String get concatKindVideo => '비디오';

  @override
  String get concatKindAudio => '오디오';

  @override
  String get concatContainer => '컨테이너';

  @override
  String get concatReencode => '재인코딩 병합';

  @override
  String get concatReencodeHint => '코덱이나 해상도가 다른 경우 활성화';

  @override
  String get engineReady => '준비됨';

  @override
  String get engineMissing => 'FFmpeg 없음';

  @override
  String get engines => '엔진';

  @override
  String get ffmpegEngine => 'FFmpeg';

  @override
  String get qaacEngine => 'qaac (Windows)';

  @override
  String get detecting => '확인 중…';

  @override
  String get available => '사용 가능';

  @override
  String get unavailable => '없음';

  @override
  String get manualDir => '수동 폴더';

  @override
  String get manualDirHint => '비워 두면 자동 탐지';

  @override
  String get restoreAuto => '자동';

  @override
  String get restoreDefault => '기본값 복원';

  @override
  String get back => '뒤로';

  @override
  String get recheck => '다시 확인';

  @override
  String get appearance => '모양';

  @override
  String get themeMode => '테마';

  @override
  String get themeSystem => '시스템';

  @override
  String get themeLight => '라이트';

  @override
  String get themeDark => '다크';

  @override
  String get accentColor => '강조색';

  @override
  String get fromWallpaper => '배경화면 색상';

  @override
  String get extracting => '추출 중…';

  @override
  String get wallpaperOnlyWindows => '배경화면 색상 추출은 Windows에서만 지원됩니다';

  @override
  String get wallpaperFailed => '배경화면 색상을 가져오지 못했습니다';

  @override
  String get customColor => '사용자 색상';

  @override
  String get settings => '설정';

  @override
  String get language => '언어';

  @override
  String get about => '정보';

  @override
  String get copyrightLine => 'Copyright © 2026 @FyodorUshakov';

  @override
  String get licenseNote =>
      'MIT + NO CLAUDE (MITNC-1.0) 라이선스로 배포됩니다. FFmpeg와 qaac는 외부 프로그램으로 호출되며 각자의 라이선스를 따릅니다.';

  @override
  String get cancel => '취소';

  @override
  String get save => '저장';

  @override
  String get close => '닫기';

  @override
  String get clearLog => '지우기';

  @override
  String get copyLog => '복사';

  @override
  String get noLog => '출력 없음';

  @override
  String get expandSidebar => '사이드바 펼치기';

  @override
  String get collapseSidebar => '사이드바 접기';

  @override
  String get showLog => '로그';

  @override
  String logStarted(int n) {
    return '작업 시작: $n개';
  }

  @override
  String logDoneAll(int ok, int fail) {
    return '완료: 성공 $ok, 실패 $fail';
  }

  @override
  String logStopped(int n) {
    return '중지됨 ($n개 완료)';
  }

  @override
  String get logTailWatermark => '출력 정상; FLAC 끝부분 부가 데이터를 무시했습니다';

  @override
  String get logDecodeWarn => '디코딩 경고가 발생했습니다. 원본 파일을 확인하세요';

  @override
  String get statusReady => '준비됨';

  @override
  String get qaacOptionalUnconfigured => '미설정(선택)';

  @override
  String get qaacMissingRuntime => 'Apple CoreAudio 런타임 누락';

  @override
  String get dropReleaseAdd => '놓아서 대기열에 추가';

  @override
  String get dropReleaseAppend => '놓아서 파일 추가';

  @override
  String dropAddedCount(int n) {
    return '$n개 파일 추가됨';
  }

  @override
  String dropAddedWithSkipped(int added, int skipped) {
    return '$added개 추가됨 ($skipped개 건너뜀)';
  }

  @override
  String get dropNoSupported => '현재 모드에서 지원하는 파일이 없습니다';

  @override
  String get exitConfirmTitle => '작업 진행 중';

  @override
  String get exitConfirmBody => '변환 작업이 진행 중입니다. 작업을 중지하고 종료할까요?';

  @override
  String get exitConfirmAction => '중지 후 종료';
}
