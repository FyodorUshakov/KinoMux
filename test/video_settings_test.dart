import 'package:flutter_test/flutter_test.dart';
import 'package:kinomux/models/video_settings.dart';

void main() {
  group('VideoSettings bug fixes', () {
    test('does not duplicate -pix_fmt yuv420p when hwAccel and pixCompat are on', () {
      final s = VideoSettings(
        codec: VideoCodec.h264,
        hwAccel: true,
        hwEncoder: 'h264_nvenc',
        pixCompat: true,
      );
      final args = s.buildArgs('C:/v/in.mp4', 'C:/out');
      final count = args.where((a) => a == '-pix_fmt').length;
      expect(count, 1);
      // NVENC VBR + -cq includes -b:v 0
      expect(args, containsAllInOrder(['-rc', 'vbr', '-cq', '23', '-b:v', '0']));
    });

    test('VideoToolbox maps CRF inversely to 1-100 -q:v scale', () {
      expect(VideoSettings.crfToVideoToolboxQ(0), 100);
      expect(VideoSettings.crfToVideoToolboxQ(51), 1);
      expect(VideoSettings.crfToVideoToolboxQ(23), inInclusiveRange(50, 60));

      final s = VideoSettings(
        codec: VideoCodec.h265,
        hwAccel: true,
        hwEncoder: 'hevc_videotoolbox',
        crf: 23,
      );
      final args = s.buildArgs('/tmp/in.mov', '/tmp/out');
      final qIdx = args.indexOf('-q:v');
      expect(qIdx, greaterThan(0));
      expect(int.parse(args[qIdx + 1]), VideoSettings.crfToVideoToolboxQ(23));
    });

    test('VP9 CRF mode includes -b:v 0', () {
      final s = VideoSettings(
        codec: VideoCodec.vp9,
        bitrateMode: VideoBitrateMode.crf,
        crf: 30,
      );
      final args = s.buildArgs('/tmp/in.mp4', '/tmp/out');
      expect(args, containsAllInOrder(['-crf', '30', '-b:v', '0']));
    });

    test('copy codec preserves container extension even if hwAccel is true', () {
      final s = VideoSettings(
        codec: VideoCodec.copy,
        hwAccel: true,
        hwEncoder: 'h264_nvenc',
      );
      expect(s.outputPathFor('/tmp/clip.mkv', '/tmp/out'), endsWith('clip.mkv'));
    });

    test('preset resolution scaling preserves portrait aspect ratio', () {
      final s = VideoSettings(resolution: '1920x1080');
      final filter = s.buildScaleFilter();
      expect(filter, isNotNull);
      expect(filter, contains('if(gte(iw,ih),min(iw,1920),-2)'));
    });

    test('custom resolution scaling fits bounding box with even dimensions', () {
      final s = VideoSettings(resolution: 'custom', customResolution: '1280x720');
      final filter = s.buildScaleFilter();
      expect(
        filter,
        'scale=1280:720:force_original_aspect_ratio=decrease:force_divisible_by=2',
      );
    });
  });
}
