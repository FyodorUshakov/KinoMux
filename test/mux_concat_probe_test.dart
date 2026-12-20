import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kinomux/models/concat_settings.dart';
import 'package:kinomux/models/mux_settings.dart';
import 'package:kinomux/models/queue_item.dart';
import 'package:kinomux/services/job_builder.dart';
import 'package:kinomux/services/probe.dart';
import 'package:kinomux/services/task_runner.dart';
import 'package:kinomux/version.dart';

void main() {
  group('MuxSettings', () {
    test('muxes video, audio, and srt subtitle into MP4 using mov_text', () {
      final s = MuxSettings(
        container: MuxContainer.mp4,
        keepOriginalAudio: true,
        shortest: true,
      );
      final args = s.buildArgs(
        'C:/v/movie.mkv',
        ['C:/a/jp.aac'],
        ['C:/s/chs.srt'],
        'C:/out',
      );
      expect(args, containsAllInOrder(['-map', '0:v:0']));
      expect(args, containsAllInOrder(['-map', '0:a?']));
      expect(args, containsAllInOrder(['-map', '1:a:0']));
      expect(args, containsAllInOrder(['-map', '2:0']));
      expect(args, containsAllInOrder(['-c:s', 'mov_text']));
      expect(args, contains('-shortest'));
    });

    test('muxes ass subtitle into MKV with stream copy', () {
      final s = MuxSettings(container: MuxContainer.mkv);
      final args = s.buildArgs('C:/v/ep.mkv', const [], ['C:/s/ep.ass'], 'C:/out');
      expect(args, isNot(contains('-c:s')));
      expect(args, containsAllInOrder(['-c', 'copy']));
    });
  });

  group('Concat & JobBuilder', () {
    test('escapes single quotes in concat demuxer list lines', () {
      final line = JobBuilder.formatConcatListLine(r"C:\Music\Don't Stop.flac");
      expect(line, r"file 'C:/Music/Don'\''t Stop.flac'");
    });

    test('compat video concat handles silent clips when allHaveAudio is false', () {
      final s = ConcatSettings(kind: ConcatKind.video, reEncode: true);
      final args = s.buildArgs(
        ['a.mp4', 'b.mp4'],
        'C:/out',
        listFile: '',
        videoSource: true,
        targetResolution: (1920, 1080),
        allHaveAudio: false,
      );
      final fc = args[args.indexOf('-filter_complex') + 1];
      expect(fc, contains('concat=n=2:v=1:a=0[v]'));
      expect(args, isNot(contains('[a]')));
    });

    test('concat job sums durations of all items', () {
      final a = QueueItem('a.mp4')..durationSec = 12.5;
      final b = QueueItem('b.mp4')..durationSec = 30.0;
      final job = JobBuilder.concatJob(
        ConcatSettings(),
        [a, b],
        'C:/out',
        listFile: 'list.txt',
      );
      expect(job?.expectedDurationSec, 42.5);
    });
  });

  group('Probe & TaskRunner parsers', () {
    test('MediaProbe ignores attached_pic cover resolution and reads Video stream', () {
      const sample = '''
Input #0, mp4, from 'sample.mp4':
  Duration: 00:02:10.50, start: 0.000000, bitrate: 3420 kb/s
  Stream #0:0(und): Video: hevc (Main), yuv420p(tv), 1080x1920 [SAR 1:1 DAR 9:16], 3200 kb/s, 30 fps
  Stream #0:1(und): Audio: flac, 96000 Hz, stereo, s32 (24 bit)
  Stream #0:2: Video: mjpeg, yuvj444p, 600x600, 90k tbr (attached pic)
''';
      final info = MediaInfo.parse(sample);
      expect(info.durationSec, closeTo(130.5, 0.01));
      expect(info.videoCodec, 'hevc');
      expect(info.width, 1080);
      expect(info.height, 1920);
      expect(info.resolution, '1080×1920');
      expect(info.bitDepth, 24);
      expect(info.bitDepthLabel, '24-bit');
      expect(info.hasAudio, isTrue);
      expect(info.hasVideo, isTrue);
    });

    test('parseQaacProgress extracts fractional percentages', () {
      expect(parseQaacProgress('[64.2%] 2:14.1/3:28.5 (48.2x)'), closeTo(0.642, 0.001));
      expect(parseQaacProgress('[100.0%] 3:28.5/3:28.5'), 1.0);
      expect(parseQaacProgress('qaac 2.88, CoreAudioToolbox 7.10.9.0'), isNull);
    });

    test('kAppVersion matches pubspec.yaml version', () {
      final pubspec = File('pubspec.yaml').readAsStringSync();
      final m = RegExp(r'^version:\s*([^\s+]+)', multiLine: true).firstMatch(pubspec);
      expect(m, isNotNull);
      expect(kAppVersion, m!.group(1));
    });
  });
}
