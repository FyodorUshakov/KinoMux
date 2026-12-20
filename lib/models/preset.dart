import 'dart:convert';

import 'app_mode.dart';
import 'audio_settings.dart';
import 'video_settings.dart';

class UserPreset {
  const UserPreset({
    required this.id,
    required this.name,
    required this.mode,
    required this.payload,
    this.builtIn = false,
  });

  final String id;
  final String name;
  final AppMode mode;
  final Map<String, dynamic> payload;
  final bool builtIn;

  factory UserPreset.fromJson(Map<String, dynamic> json) {
    return UserPreset(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      mode: AppMode.values.asNameMap()[json['mode']] ?? AppMode.audio,
      payload: Map<String, dynamic>.from(
        (json['payload'] as Map?) ?? const {},
      ),
      builtIn: false,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'mode': mode.name,
        'payload': payload,
      };

  static List<UserPreset> builtInPresets({required bool qaacAvailable}) => [
        UserPreset(
          id: 'builtin_audio_aac_256',
          name: qaacAvailable ? 'AAC · qaac TVBR 91' : 'AAC · 256 kbps',
          mode: AppMode.audio,
          builtIn: true,
          payload: AudioSettings(
            codec: AudioCodec.aac,
            aacBackend: qaacAvailable ? AacBackend.qaac : AacBackend.ffmpeg,
            qaacMode: QaacMode.tvbr,
            qaacQuality: 91,
            bitrate: 256,
          ).toJson(),
        ),
        UserPreset(
          id: 'builtin_audio_flac_24',
          name: 'FLAC · 24-bit',
          mode: AppMode.audio,
          builtIn: true,
          payload: AudioSettings(
            codec: AudioCodec.flac,
            bitDepth: 24,
            flacCompression: 6,
          ).toJson(),
        ),
        UserPreset(
          id: 'builtin_audio_opus_160',
          name: 'Opus · 160 kbps',
          mode: AppMode.audio,
          builtIn: true,
          payload: AudioSettings(
            codec: AudioCodec.opus,
            bitrateMode: AudioBitrateMode.vbr,
            bitrate: 160,
          ).toJson(),
        ),
        UserPreset(
          id: 'builtin_audio_mp3_320',
          name: 'MP3 · 320 kbps',
          mode: AppMode.audio,
          builtIn: true,
          payload: AudioSettings(
            codec: AudioCodec.mp3,
            bitrateMode: AudioBitrateMode.cbr,
            bitrate: 320,
          ).toJson(),
        ),
        UserPreset(
          id: 'builtin_video_h264_1080',
          name: 'H.264 · 1080p CRF 21',
          mode: AppMode.video,
          builtIn: true,
          payload: VideoSettings(
            codec: VideoCodec.h264,
            resolution: '1920x1080',
            crf: 21,
            preset: 'medium',
          ).toJson(),
        ),
        UserPreset(
          id: 'builtin_video_hevc_23',
          name: 'H.265 · CRF 23',
          mode: AppMode.video,
          builtIn: true,
          payload: VideoSettings(
            codec: VideoCodec.h265,
            resolution: 'keep',
            crf: 23,
            preset: 'medium',
          ).toJson(),
        ),
        UserPreset(
          id: 'builtin_video_compact_720',
          name: 'H.264 · 720p CRF 25',
          mode: AppMode.video,
          builtIn: true,
          payload: VideoSettings(
            codec: VideoCodec.h264,
            resolution: '1280x720',
            crf: 25,
            audioTrack: VideoAudioTrack.aac,
            audioBitrate: 128,
          ).toJson(),
        ),
      ];

  static String encodeList(List<UserPreset> list) =>
      jsonEncode(list.where((e) => !e.builtIn).map((e) => e.toJson()).toList());

  static List<UserPreset> decodeList(String raw) {
    try {
      final arr = jsonDecode(raw) as List<dynamic>;
      return arr
          .whereType<Map<String, dynamic>>()
          .map(UserPreset.fromJson)
          .where((p) => p.id.isNotEmpty && p.name.isNotEmpty)
          .toList();
    } catch (_) {
      return const [];
    }
  }
}
