import 'dart:convert';

import 'app_mode.dart';

enum ConcatKind { video, audio }

enum ConcatContainer { auto, mp4, mkv, mov, webm, ts }

extension ConcatContainerX on ConcatContainer {
  String? get ext => this == ConcatContainer.auto ? null : name;
}

class ConcatSettings {
  ConcatKind kind;
  ConcatContainer container;
  bool reEncode;
  String extraArgs;

  ConcatSettings({
    this.kind = ConcatKind.video,
    this.container = ConcatContainer.auto,
    this.reEncode = false,
    this.extraArgs = '',
  });

  String outputPathFor(List<String> inputs, String outDir) {
    final first = inputs.first;
    final stem = fileStemOf(first);
    if (kind == ConcatKind.audio) {
      final src = extensionOf(first);
      final ext = reEncode
          ? 'wav'
          : (audioExtensions.contains(src) ? src : 'm4a');
      return safeOutputPath(outDir, first, '${stem}_concat', ext);
    }
    String ext;
    final c = container.ext;
    if (c != null) {
      ext = c;
    } else {
      final src = extensionOf(first);
      ext = ['mp4', 'mkv', 'mov', 'webm', 'ts', 'avi', 'flv'].contains(src)
          ? src
          : (isVideoExtension(first)
              ? 'mp4'
              : (audioExtensions.contains(src) ? src : 'm4a'));
    }
    return safeOutputPath(outDir, first, '${stem}_concat', ext);
  }

  /// Builds concat args. [allHaveAudio] controls whether audio streams are mapped
  /// in compat video mode (prevents failures when joining silent screen recordings).
  List<String> buildArgs(
    List<String> inputs,
    String outDir, {
    required String listFile,
    required bool videoSource,
    (int, int)? targetResolution,
    bool allHaveAudio = true,
  }) {
    final output = outputPathFor(inputs, outDir);
    final args = <String>['-hide_banner', '-y'];

    if (reEncode) {
      for (final p in inputs) {
        args.addAll(['-i', p]);
      }
      final n = inputs.length;
      if (kind == ConcatKind.audio || !videoSource) {
        final chain = StringBuffer();
        final labels = <String>[];
        for (var i = 0; i < n; i++) {
          chain.write(
            '[$i:a]aresample=48000,aformat=channel_layouts=stereo[a$i];',
          );
          labels.add('[a$i]');
        }
        chain.write('${labels.join()}concat=n=$n:v=0:a=1[a]');
        args.addAll([
          '-filter_complex',
          chain.toString(),
          '-map',
          '[a]',
          '-c:a',
          kind == ConcatKind.audio ? 'pcm_s16le' : 'aac',
          if (kind != ConcatKind.audio) ...['-b:a', '256k'],
        ]);
      } else {
        final w = targetResolution?.$1;
        final h = targetResolution?.$2;
        final chain = StringBuffer();
        final labels = <String>[];
        for (var i = 0; i < n; i++) {
          if (w != null && h != null) {
            chain.write(
              '[$i:v]scale=$w:$h:force_original_aspect_ratio=decrease,'
              'pad=$w:$h:(ow-iw)/2:(oh-ih)/2,setsar=1,format=yuv420p[v$i];',
            );
          } else {
            chain.write('[$i:v]setsar=1,format=yuv420p[v$i];');
          }
          if (allHaveAudio) {
            chain.write(
              '[$i:a]aresample=48000,aformat=channel_layouts=stereo[a$i];',
            );
            labels.addAll(['[v$i]', '[a$i]']);
          } else {
            labels.add('[v$i]');
          }
        }
        if (allHaveAudio) {
          chain.write('${labels.join()}concat=n=$n:v=1:a=1[v][a]');
          args.addAll([
            '-filter_complex', chain.toString(),
            '-map', '[v]',
            '-map', '[a]',
            '-c:v', 'libx265',
            '-crf', '23',
            '-preset', 'medium',
            '-pix_fmt', 'yuv420p',
            '-c:a', 'aac',
            '-b:a', '256k',
          ]);
        } else {
          chain.write('${labels.join()}concat=n=$n:v=1:a=0[v]');
          args.addAll([
            '-filter_complex', chain.toString(),
            '-map', '[v]',
            '-c:v', 'libx265',
            '-crf', '23',
            '-preset', 'medium',
            '-pix_fmt', 'yuv420p',
          ]);
        }
      }
    } else {
      args.addAll(['-f', 'concat', '-safe', '0', '-i', listFile, '-c', 'copy']);
    }

    args.addAll(splitExtraArgs(extraArgs));
    args.add(output);
    return args;
  }

  factory ConcatSettings.fromJson(Map<String, dynamic> json) {
    return ConcatSettings(
      kind: ConcatKind.values.asNameMap()[json['kind']] ?? ConcatKind.video,
      container: ConcatContainer.values.asNameMap()[json['container']] ??
          ConcatContainer.auto,
      reEncode: json['reEncode'] as bool? ?? false,
      extraArgs: json['extraArgs'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'kind': kind.name,
        'container': container.name,
        'reEncode': reEncode,
        'extraArgs': extraArgs,
      };

  String encode() => jsonEncode(toJson());

  static ConcatSettings decode(String raw) {
    try {
      return ConcatSettings.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return ConcatSettings();
    }
  }
}
