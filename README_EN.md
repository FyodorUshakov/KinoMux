# KinoMux

[简体中文](README.md) | **English**

Desktop audio/video converter, muxer, and joiner powered by FFmpeg (with optional qaac CoreAudio AAC support on Windows). Runs on Windows, Linux, and macOS with 6 interface languages.

> [!NOTE]
> **Platform Support Note**: The author only owns a **Windows** machine, so that is the only platform where this app has been tested. Cross-platform code for macOS and Linux has been written, though whether it survives contact with real hardware currently rests on luck and the laws of physics. macOS users will have to test it themselves — it is difficult to make peace with macOS without owning a Mac; still, if anyone wishes to sponsor a MacBook Pro or Mac mini, the author would gladly end this long-distance relationship. Issues and PRs on non-Windows platforms are welcome.

## Features

- **Audio**: AAC, MP3, FLAC, ALAC, WAV, Opus, Vorbis. Accepts both audio and video files (extracts audio automatically). When encoding AAC on Windows, switch between FFmpeg and **qaac** (TVBR / CVBR / CBR / ABR / HE-AAC, normalize, limiter, lowpass, gain, DRC, artwork copy; non-native inputs pipe automatically via FFmpeg WAV). Supports `aac_at` on macOS.
- **Video**: H.264, H.265, AV1, VP9, MPEG-4, or stream copy. Probes candidate GPU encoders with a 1-frame test so only working hardware encoders (NVENC / QSV / AMF / VideoToolbox / VAAPI) are offered. Preserves aspect ratio for portrait videos.
- **Mux**: Losslessly combine video, multiple audio tracks, and external subtitles (SRT / ASS / VTT / SUP) into MP4 / MKV / MOV / WebM / TS, with options to keep original audio and `-shortest`.
- **Concat**: Drag-to-reorder video or audio concatenation in lossless stream-copy mode or compatibility re-encode mode.
- **Extras**: Saved presets, live command preview, extra CLI flags, retry failed items, reveal output in folder, Light/Dark/System themes, and Windows wallpaper color sampling.

## External Tools

KinoMux does not bundle encoders; external binaries need to be provided separately.

### 1. FFmpeg (required, all platforms)

#### Where to get FFmpeg

- **Windows**
  - **Prebuilt archives** (listed on [ffmpeg.org](https://ffmpeg.org/download.html#build-windows)):
    - [gyan.dev](https://www.gyan.dev/ffmpeg/builds/) — `ffmpeg-release-essentials.zip` (or `ffmpeg-release-full.zip`)
    - [BtbN/FFmpeg-Builds](https://github.com/BtbN/FFmpeg-Builds/releases) — e.g. `ffmpeg-master-latest-win64-gpl.zip`
    - After extracting, the binary is located inside the archive's `bin\ffmpeg.exe` folder (if you download a `shared` build, keep all sibling `.dll` files alongside `ffmpeg.exe`).
  - **Package managers** (automatically added to `PATH`):
    ```powershell
    winget install Gyan.FFmpeg
    # or
    scoop install ffmpeg
    ```
- **macOS**
  - **Recommended via [Homebrew](https://brew.sh/)** (includes Apple AudioToolbox `aac_at` support):
    ```bash
    brew install ffmpeg
    ```
  - Or download a static binary linked from [ffmpeg.org](https://ffmpeg.org/download.html#build-mac).
- **Linux**
  - **Via your distro's package manager**:
    ```bash
    # Debian / Ubuntu
    sudo apt install ffmpeg

    # Arch Linux
    sudo pacman -S ffmpeg

    # Fedora (requires RPM Fusion)
    sudo dnf install ffmpeg
    ```
  - Or grab a static build from [BtbN/FFmpeg-Builds](https://github.com/BtbN/FFmpeg-Builds/releases) / [ffmpeg.org](https://ffmpeg.org/download.html#build-linux).

#### How KinoMux discovers FFmpeg

KinoMux looks for `ffmpeg.exe` (Windows) or `ffmpeg` (macOS / Linux) in the following order — **any one of these works**:

1. **Custom folder in Settings** (most reliable): Open **Settings → Engines → FFmpeg** and select the folder that **directly contains `ffmpeg.exe` / `ffmpeg`** (for example the extracted `bin` folder, not the outer zip folder), then save.
2. **Next to the app** (portable setup): Place the binary in an `ffmpeg` subfolder next to the KinoMux executable (e.g. `KinoMux\ffmpeg\ffmpeg.exe`), or directly beside the executable.
3. **System `PATH`**: Installed via `winget` / `scoop` / `brew` / `apt`, or added manually to `PATH` (restart KinoMux after changing `PATH`).
4. **Common default locations**:
   - **Windows**: `C:\ffmpeg\bin`, `C:\ffmpeg`, `E:\ffmpeg\bin`, `F:\ffmpeg\bin`, and any top-level folder containing `ffmpeg` (or its `bin` subfolder) under `C:\`, `E:\`, or `F:\`.
   - **macOS / Linux**: `/usr/bin`, `/usr/local/bin`, `/opt/homebrew/bin`, `/opt/ffmpeg/bin`, `/usr/local/ffmpeg/bin`.

---

### 2. qaac (optional, Windows only)

> **qaac is Windows-only** and is not used on macOS or Linux (on macOS, FFmpeg already exposes Apple's native `aac_at` encoder; on Linux, use FFmpeg's built-in AAC encoder).

#### Where to get qaac

1. **Download qaac**: Get the latest release archive from [nu774/qaac Releases](https://github.com/nu774/qaac/releases) and extract the **`x64`** folder (KinoMux specifically looks for the 64-bit binary **`qaac64.exe`**).
2. **Install Apple CoreAudio runtime (required)**: `qaac64.exe` requires Apple's `CoreAudioToolbox.dll` libraries. Choose either method:
   - Install the desktop installer of [iTunes for Windows (64-bit)](https://www.apple.com/itunes/download/win64) (**not** the Microsoft Store version); or
   - Without installing iTunes, use [nu774/makeportable](https://github.com/nu774/makeportable) to extract the `QTfiles64` folder from the iTunes installer and place it alongside `qaac64.exe` (see the [qaac Installation Wiki](https://github.com/nu774/qaac/wiki/Installation)).

#### How KinoMux discovers qaac

KinoMux searches for `qaac64.exe` in the following order and runs `qaac64.exe --check` to verify that CoreAudioToolbox is working:

1. **Custom folder in Settings**: Open **Settings → Engines → qaac (Windows)**, select the folder containing `qaac64.exe`, and save.
2. **Next to the app** (portable setup): Create a `qaac` folder next to `KinoMux.exe` and place `qaac64.exe` inside it (along with `QTfiles64` if using portable libraries, e.g. `KinoMux\qaac\qaac64.exe` and `KinoMux\qaac\QTfiles64\`), or place them directly beside `KinoMux.exe`.
3. **System `PATH`**.
4. **Common default locations**: `%LOCALAPPDATA%\qaac_engine`, `E:\qaac`, `C:\qaac`, `F:\qaac`.

## Development

```bash
flutter pub get
flutter test
flutter run -d windows   # or -d linux / -d macos
```

## License

Licensed under the [MIT + NO CLAUDE License (MITNC-1.0)](LICENSE) (`LicenseRef-MITNC-1.0`). FFmpeg and qaac are invoked externally and remain subject to their respective licenses.
