# KinoMux

[简体中文](README.md) | **English**

Desktop audio/video converter, muxer, and joiner powered by FFmpeg (with optional qaac CoreAudio AAC support on Windows). Runs on Windows, Linux, and macOS with 6 interface languages.

## Features

- **Audio**: AAC, MP3, FLAC, ALAC, WAV, Opus, Vorbis. Accepts both audio and video files (extracts audio automatically). When encoding AAC on Windows, switch between FFmpeg and **qaac** (TVBR / CVBR / CBR / ABR / HE-AAC, normalize, limiter, lowpass, gain, DRC, artwork copy; non-native inputs pipe automatically via FFmpeg WAV). Supports `aac_at` on macOS.
- **Video**: H.264, H.265, AV1, VP9, MPEG-4, or stream copy. Probes candidate GPU encoders with a 1-frame test so only working hardware encoders (NVENC / QSV / AMF / VideoToolbox / VAAPI) are offered. Preserves aspect ratio for portrait videos.
- **Mux**: Losslessly combine video, multiple audio tracks, and external subtitles (SRT / ASS / VTT / SUP) into MP4 / MKV / MOV / WebM / TS, with options to keep original audio and `-shortest`.
- **Concat**: Drag-to-reorder video or audio concatenation in lossless stream-copy mode or compatibility re-encode mode.
- **Extras**: Saved presets, live command preview, extra CLI flags, retry failed items, reveal output in folder, Light/Dark/System themes, and Windows wallpaper color sampling.

## External Tools

### FFmpeg (required)

Search order:
1. Custom folder in Settings
2. `ffmpeg` folder next to the executable
3. System `PATH`
4. Common install paths (`/usr/bin`, `/opt/homebrew/bin`, `C:\ffmpeg\bin`, etc.)

### qaac (optional, Windows only)

Place `qaac64.exe` and its libraries in a `qaac` folder next to `KinoMux.exe`, add it to `PATH`, or configure the folder under **Settings → Engines**.

## Development

```bash
flutter pub get
flutter test
flutter run -d windows   # or -d linux / -d macos
```

## License

Licensed under the [MIT + NO CLAUDE License (MITNC-1.0)](LICENSE) (`LicenseRef-MITNC-1.0`). FFmpeg and qaac are invoked externally and remain subject to their respective licenses.
