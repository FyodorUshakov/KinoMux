import 'package:flutter_test/flutter_test.dart';
import 'package:kinomux/models/audio_settings.dart';
import 'package:kinomux/models/job.dart';
import 'package:kinomux/models/queue_item.dart';
import 'package:kinomux/services/job_builder.dart';

void main() {
  group('AudioSettings FFmpeg', () {
    test('WAV bitDepth selects pcm codec instead of invalid sample_fmt', () {
      for (final (bits, expectedCodec) in const [
        (16, 'pcm_s16le'),
        (24, 'pcm_s24le'),
        (32, 'pcm_s32le'),
      ]) {
        final s = AudioSettings(codec: AudioCodec.wav, bitDepth: bits);
        final args = s.buildFfmpegArgs('C:/music/a.flac', 'C:/out');
        final cIdx = args.indexOf('-c:a');
        expect(cIdx, greaterThanOrEqualTo(0));
        expect(args[cIdx + 1], expectedCodec);
        expect(args.contains('-sample_fmt'), isFalse);
      }
    });

    test('extracting audio from video does not copy video stream as artwork', () {
      final s = AudioSettings(codec: AudioCodec.aac);
      final args = s.buildFfmpegArgs('C:/vid/clip.mp4', 'C:/out');
      expect(args.contains('-c:v'), isFalse);
      expect(args.contains('0:v?'), isFalse);
    });

    test('audio source with cover-capable container copies artwork', () {
      final s = AudioSettings(codec: AudioCodec.flac);
      final args = s.buildFfmpegArgs('C:/music/track.flac', 'C:/out');
      expect(args.contains('0:v?'), isTrue);
      expect(args.contains('-c:v'), isTrue);
    });

    test('Opus mono bitrate clamp caps above 256 kbps', () {
      expect(AudioSettings.opusClampForChannels(320, 'mono'), 256);
      expect(AudioSettings.opusClampForChannels(320, '1'), 256);
      expect(AudioSettings.opusClampForChannels(192, 'mono'), isNull);
      expect(AudioSettings.opusClampForChannels(320, 'stereo'), isNull);
    });
  });

  group('AudioSettings Apple qaac integration', () {
    test('native FLAC uses direct qaac64 job with TVBR and advanced flags', () {
      final s = AudioSettings(
        codec: AudioCodec.aac,
        aacBackend: AacBackend.qaac,
        qaacMode: QaacMode.tvbr,
        qaacQuality: 91,
        qaacLimiter: true,
        qaacNormalize: true,
        qaacLowpass: 18000,
        qaacGain: -1.5,
        qaacDrc: '-20:4:6:10:200',
        qaacCopyArtwork: true,
        qaacSmartPadding: false,
      );
      final job = JobBuilder.audioJob(s, QueueItem('C:/a/song.flac'), 'C:/out');
      expect(job.engine, JobEngine.qaac);
      expect(job.args, containsAllInOrder(['-V', '91']));
      expect(job.args, contains('--limiter'));
      expect(job.args, contains('-N'));
      expect(job.args, containsAllInOrder(['--lowpass', '18000']));
      expect(job.args, containsAllInOrder(['--gain', '-1.50']));
      expect(job.args, containsAllInOrder(['--drc', '-20:4:6:10:200']));
      expect(job.args, contains('--copy-artwork'));
      expect(job.args, contains('--no-smart-padding'));
      expect(job.args.last, 'C:/a/song.flac');
      expect(job.fallbackPipeArgs, containsAllInOrder(['-f', 'wav', 'pipe:1']));
      expect(job.fallbackQaacPipeArgs.last, '-');
    });

    test('ALAC / m4a files route through FFmpeg -> qaac pipe and preserve tags/artwork', () {
      final s = AudioSettings(
        codec: AudioCodec.aac,
        aacBackend: AacBackend.qaac,
        qaacMode: QaacMode.tvbr,
        qaacQuality: 127,
        copyMetadata: true,
        qaacCopyArtwork: true,
      );
      final job = JobBuilder.audioJob(s, QueueItem('C:/a/alac_song.m4a'), 'C:/out');
      expect(job.engine, JobEngine.ffmpegToQaac);
      expect(job.args, containsAllInOrder(['-f', 'wav', 'pipe:1']));
      expect(job.pipeArgs, containsAllInOrder(['-V', '127']));
      expect(job.pipeArgs, contains('--ignorelength'));
      expect(job.copyPipeMetadata, isTrue);
      expect(job.copyPipeArtwork, isTrue);
    });

    test('non-native video input (mp4) uses FFmpeg -> qaac pipe without copying video stream as artwork', () {
      final s = AudioSettings(
        codec: AudioCodec.aac,
        aacBackend: AacBackend.qaac,
        qaacMode: QaacMode.he,
        qaacBitrate: 96,
      );
      final job = JobBuilder.audioJob(s, QueueItem('C:/v/live.mp4'), 'C:/out');
      expect(job.engine, JobEngine.ffmpegToQaac);
      expect(job.args, containsAllInOrder(['-f', 'wav', 'pipe:1']));
      expect(job.pipeArgs, containsAllInOrder(['--he', '-v', '96']));
      expect(job.pipeArgs, contains('--ignorelength'));
      expect(job.pipeArgs, isNot(contains('--copy-artwork')));
      expect(job.copyPipeArtwork, isFalse);
      expect(job.pipeArgs.last, '-');
    });
  });
}
