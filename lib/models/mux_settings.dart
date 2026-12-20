import 'dart:convert';

import 'app_mode.dart';

enum MuxContainer { mp4, mkv, mov, webm, ts }

extension MuxContainerX on MuxContainer {
  String get label => switch (this) {
        MuxContainer.mp4 => 'MP4',
        MuxContainer.mkv => 'MKV',
        MuxContainer.mov => 'MOV',
        MuxContainer.webm => 'WebM',
        MuxContainer.ts => 'TS',
      };

  String get ext => name;
}

class MuxSettings {
  MuxContainer container;
  bool copyMetadata;
  bool keepOriginalAudio;
  bool shortest;
  String extraArgs;

  MuxSettings({
    this.container = MuxContainer.mp4,
    this.copyMetadata = true,
    this.keepOriginalAudio = false,
    this.shortest = false,
    this.extraArgs = '',
  });

  String outputPathFor(String videoFile, String outDir) {
    return safeOutputPath(outDir, videoFile, fileStemOf(videoFile), container.ext);
  }

  /// Lossless remux of video + optional audio tracks + optional subtitle tracks.
  List<String> buildArgs(
    String videoFile,
    List<String> audioFiles,
    List<String> subtitleFiles,
    String outDir,
  ) {
    final args = <String>['-hide_banner', '-y', '-i', videoFile];
    for (final a in audioFiles) {
      args.addAll(['-i', a]);
    }
    for (final s in subtitleFiles) {
      args.addAll(['-i', s]);
    }

    if (audioFiles.isEmpty && subtitleFiles.isEmpty) {
      args.addAll(['-c', 'copy']);
    } else {
      args.addAll(['-map', '0:v:0']);
      if (keepOriginalAudio || audioFiles.isEmpty) {
        args.addAll(['-map', '0:a?']);
      }
      var idx = 1;
      for (var i = 0; i < audioFiles.length; i++, idx++) {
        args.addAll(['-map', '$idx:a:0']);
      }
      if (subtitleFiles.isEmpty) {
        args.addAll(['-map', '0:s?']);
      } else {
        for (var i = 0; i < subtitleFiles.length; i++, idx++) {
          args.addAll(['-map', '$idx:0']);
        }
      }
      args.addAll(['-c', 'copy']);
      // MP4/MOV require mov_text for text-based subtitles (srt/ass/vtt).
      if (subtitleFiles.isNotEmpty &&
          (container == MuxContainer.mp4 || container == MuxContainer.mov)) {
        final hasTextSub = subtitleFiles.any((f) {
          final ext = extensionOf(f);
          return ext == 'srt' || ext == 'ass' || ext == 'ssa' || ext == 'vtt';
        });
        if (hasTextSub) {
          args.addAll(['-c:s', 'mov_text']);
        }
      }
    }

    if (shortest) {
      args.add('-shortest');
    }
    if (copyMetadata) {
      args.addAll(['-map_metadata', '0']);
    } else {
      args.addAll(['-map_metadata', '-1']);
    }

    args.addAll(splitExtraArgs(extraArgs));
    args.add(outputPathFor(videoFile, outDir));
    return args;
  }

  factory MuxSettings.fromJson(Map<String, dynamic> json) {
    return MuxSettings(
      container: MuxContainer.values.asNameMap()[json['container']] ??
          MuxContainer.mp4,
      copyMetadata: json['copyMetadata'] as bool? ?? true,
      keepOriginalAudio: json['keepOriginalAudio'] as bool? ?? false,
      shortest: json['shortest'] as bool? ?? false,
      extraArgs: json['extraArgs'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'container': container.name,
        'copyMetadata': copyMetadata,
        'keepOriginalAudio': keepOriginalAudio,
        'shortest': shortest,
        'extraArgs': extraArgs,
      };

  String encode() => jsonEncode(toJson());

  static MuxSettings decode(String raw) {
    try {
      return MuxSettings.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return MuxSettings();
    }
  }
}
