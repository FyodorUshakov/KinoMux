// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appName => 'KinoMux';

  @override
  String get modeAudio => 'Аудио';

  @override
  String get modeVideo => 'Видео';

  @override
  String get modeMux => 'Муксинг';

  @override
  String get modeConcat => 'Склейка';

  @override
  String get panelQueue => 'Очередь';

  @override
  String get panelOptions => 'Параметры';

  @override
  String get panelLog => 'Журнал';

  @override
  String itemCount(int n) {
    return '$n';
  }

  @override
  String get addFiles => 'Добавить файлы';

  @override
  String get addFolder => 'Добавить папку';

  @override
  String get clearQueue => 'Очистить';

  @override
  String get retryFailed => 'Повторить ошибки';

  @override
  String get revealInFolder => 'Показать в папке';

  @override
  String get remove => 'Удалить';

  @override
  String get dropHintAudio =>
      'Перетащите аудио или видео сюда, либо добавьте сверху';

  @override
  String get dropHintVideo => 'Перетащите видео сюда, либо добавьте сверху';

  @override
  String get dropHintConcat =>
      'Добавьте минимум 2 файла; перетаскивайте для смены порядка';

  @override
  String get dropMore => 'Перетащите ещё файлы или папки';

  @override
  String get statusQueued => 'В очереди';

  @override
  String get statusRunning => 'В работе';

  @override
  String get statusDone => 'Готово';

  @override
  String get statusDoneWarn => 'Готово (предупр.)';

  @override
  String get statusFailed => 'Ошибка';

  @override
  String get statusCancelled => 'Остановлено';

  @override
  String get outputDir => 'Вывод';

  @override
  String get sameAsSource => 'Папка исходника';

  @override
  String get browse => 'Обзор';

  @override
  String get resetDir => 'Как у исходника';

  @override
  String get parallelJobs => 'Потоки';

  @override
  String get start => 'Старт';

  @override
  String get stop => 'Стоп';

  @override
  String get commandPreview => 'Команда';

  @override
  String get copyCommand => 'Копировать команду';

  @override
  String get copied => 'Скопировано';

  @override
  String get extraArgs => 'Доп. флаги';

  @override
  String get extraArgsHint => 'Необязательные аргументы в конец команды';

  @override
  String get preset => 'Пресет';

  @override
  String get presetCustom => 'Текущие';

  @override
  String get savePreset => 'Сохранить пресет';

  @override
  String get presetName => 'Название пресета';

  @override
  String get deletePreset => 'Удалить';

  @override
  String get codec => 'Кодек';

  @override
  String get aacBackend => 'Кодировщик AAC';

  @override
  String get backendFfmpeg => 'FFmpeg';

  @override
  String get backendQaac => 'qaac (Apple)';

  @override
  String get backendAudioToolbox => 'AudioToolbox';

  @override
  String get qaacUnavailableHint =>
      'qaac64.exe не найден; укажите папку в настройках';

  @override
  String get qaacPipeHint =>
      'Неподдерживаемые напрямую форматы декодируются через FFmpeg → WAV → qaac';

  @override
  String get qaacMode => 'Режим битрейта';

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
  String get qaacQuality => 'Качество TVBR';

  @override
  String get qaacHighestBitrate => 'Максимальный доступный битрейт';

  @override
  String get qaacAdvanced => 'Параметры qaac';

  @override
  String get qaacCopyArtwork => 'Копировать обложку';

  @override
  String get qaacSmartPadding => 'Бесшовное воспроизведение';

  @override
  String get qaacThreading => 'Многопоточность';

  @override
  String get qaacNice => 'Низкий приоритет';

  @override
  String get qaacVerbose => 'Подробный журнал';

  @override
  String get qaacNormalize => 'Нормализация (-N)';

  @override
  String get qaacLimiter => 'Лимитер (--limiter)';

  @override
  String get qaacLowpass => 'ФНЧ (Гц)';

  @override
  String get qaacGain => 'Усиление (дБ)';

  @override
  String get qaacDrc => 'DRC';

  @override
  String get qaacDrcHint => 'порог:соотн:колено:атака:спад';

  @override
  String get sampleRate => 'Частота';

  @override
  String get keepOriginal => 'Как в исходнике';

  @override
  String get autoSelect => 'Авто';

  @override
  String get copyMetadata => 'Сохранять метаданные';

  @override
  String get bitDepth => 'Разрядность';

  @override
  String get flacCompression => 'Сжатие FLAC';

  @override
  String get bitrateMode => 'Контроль битрейта';

  @override
  String get modeCbr => 'CBR';

  @override
  String get modeVbr => 'VBR';

  @override
  String get modeAbr => 'ABR';

  @override
  String get modeCrf => 'CRF';

  @override
  String get bitrate => 'Битрейт';

  @override
  String get maxBitrate => 'Макс. битрейт';

  @override
  String get vbrQuality => 'Качество';

  @override
  String get coverNotSupported =>
      'Контейнер не поддерживает обложку; она будет пропущена';

  @override
  String get videoCodec => 'Видеокодек';

  @override
  String get codecCopy => 'Копировать поток';

  @override
  String get hwAccel => 'Аппаратное ускорение';

  @override
  String get hwEncoder => 'GPU-кодировщик';

  @override
  String get hwNoneVerified => 'Рабочие аппаратные кодировщики не обнаружены';

  @override
  String get hwPreset => 'Пресет GPU';

  @override
  String get encodePreset => 'Пресет';

  @override
  String get resolution => 'Разрешение';

  @override
  String get customResolution => 'Своё';

  @override
  String get customWidth => 'Ширина';

  @override
  String get customHeight => 'Высота';

  @override
  String get crfQuality => 'Качество (CRF)';

  @override
  String get vtQuality => 'Качество (VideoToolbox)';

  @override
  String get frameRate => 'Кадры/с';

  @override
  String get audioTrack => 'Аудиодорожка';

  @override
  String get trackKeep => 'Копировать';

  @override
  String get trackAac => 'AAC';

  @override
  String get trackMp3 => 'MP3';

  @override
  String get trackOpus => 'Opus';

  @override
  String get trackNone => 'Удалить';

  @override
  String get audioBitrate => 'Битрейт аудио';

  @override
  String get pixCompat => 'Совместимость yuv420p';

  @override
  String get muxVideoTrack => 'Видео';

  @override
  String get muxAudioTracks => 'Аудиодорожки';

  @override
  String get muxSubTracks => 'Субтитры';

  @override
  String get selectFile => 'Выбрать';

  @override
  String get addTrack => 'Добавить';

  @override
  String get container => 'Контейнер';

  @override
  String get keepOrigAudio => 'Оставить исходный звук';

  @override
  String get shortest => 'Обрезать по короткой (-shortest)';

  @override
  String get muxEmptyVideo => 'Выберите видеофайл';

  @override
  String get muxOptional => 'Необязательно';

  @override
  String get concatKindVideo => 'Видео';

  @override
  String get concatKindAudio => 'Аудио';

  @override
  String get concatContainer => 'Контейнер';

  @override
  String get concatReencode => 'Перекодировать';

  @override
  String get concatReencodeHint =>
      'Включите при несовпадении кодеков или размеров';

  @override
  String get engineReady => 'Готово';

  @override
  String get engineMissing => 'Нет FFmpeg';

  @override
  String get engines => 'Движки';

  @override
  String get ffmpegEngine => 'FFmpeg';

  @override
  String get qaacEngine => 'qaac (Windows)';

  @override
  String get detecting => 'Проверка…';

  @override
  String get available => 'Доступен';

  @override
  String get unavailable => 'Не найден';

  @override
  String get manualDir => 'Папка вручную';

  @override
  String get manualDirHint => 'Оставьте пустым для автопоиска';

  @override
  String get restoreAuto => 'Авто';

  @override
  String get restoreDefault => 'По умолчанию';

  @override
  String get back => 'Назад';

  @override
  String get recheck => 'Проверить';

  @override
  String get appearance => 'Оформление';

  @override
  String get themeMode => 'Тема';

  @override
  String get themeSystem => 'Системная';

  @override
  String get themeLight => 'Светлая';

  @override
  String get themeDark => 'Тёмная';

  @override
  String get accentColor => 'Акцент';

  @override
  String get fromWallpaper => 'Из обоев';

  @override
  String get extracting => 'Анализ…';

  @override
  String get wallpaperOnlyWindows =>
      'Выбор цвета из обоев доступен только на Windows';

  @override
  String get wallpaperFailed => 'Не удалось получить цвет обоев';

  @override
  String get customColor => 'Свой цвет';

  @override
  String get settings => 'Настройки';

  @override
  String get language => 'Язык';

  @override
  String get about => 'О программе';

  @override
  String get copyrightLine => 'Copyright © 2026 @FyodorUshakov';

  @override
  String get licenseNote =>
      'Распространяется под лицензией MIT + NO CLAUDE (MITNC-1.0). FFmpeg и qaac вызываются как внешние программы и подчиняются собственным лицензиям.';

  @override
  String get cancel => 'Отмена';

  @override
  String get save => 'Сохранить';

  @override
  String get close => 'Закрыть';

  @override
  String get clearLog => 'Очистить';

  @override
  String get copyLog => 'Копировать';

  @override
  String get noLog => 'Нет записей';

  @override
  String get expandSidebar => 'Развернуть панель';

  @override
  String get collapseSidebar => 'Свернуть панель';

  @override
  String get showLog => 'Журнал';

  @override
  String logStarted(int n) {
    return 'Запуск: $n';
  }

  @override
  String logDoneAll(int ok, int fail) {
    return 'Готово: $ok усп., $fail ош.';
  }

  @override
  String logStopped(int n) {
    return 'Остановлено ($n готово)';
  }

  @override
  String get logTailWatermark =>
      'Файл корректен; хвостовые данные FLAC проигнорированы';

  @override
  String get logDecodeWarn =>
      'Обнаружены предупреждения декодирования; проверьте исходник';

  @override
  String get statusReady => 'Готово';

  @override
  String get qaacOptionalUnconfigured => 'Не настроен (необязательно)';

  @override
  String get qaacMissingRuntime => 'Отсутствует Apple CoreAudio runtime';

  @override
  String get dropReleaseAdd => 'Отпустите, чтобы добавить в очередь';

  @override
  String get dropReleaseAppend => 'Отпустите, чтобы добавить файлы';

  @override
  String dropAddedCount(int n) {
    return 'Добавлено файлов: $n';
  }

  @override
  String dropAddedWithSkipped(int added, int skipped) {
    return 'Добавлено: $added (пропущено: $skipped)';
  }

  @override
  String get dropNoSupported => 'Нет файлов, поддерживаемых текущим режимом';

  @override
  String get exitConfirmTitle => 'Выполняются задачи';

  @override
  String get exitConfirmBody =>
      'Обработка ещё идёт. Остановить задачи и выйти?';

  @override
  String get exitConfirmAction => 'Остановить и выйти';
}
