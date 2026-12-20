# KinoMux

**简体中文** | [English](README_EN.md)

桌面端音视频转码、封装与拼接工具，外部调用 FFmpeg（Windows 下可选接入 qaac 编码 Apple AAC），支持 Windows / Linux / macOS，内置 6 种界面语言。

## 主要功能

- **音频**：支持 AAC、MP3、FLAC、ALAC、WAV、Opus、Vorbis；支持直接拖入视频提取音轨；Windows 下选择 AAC 时可切换 **qaac (CoreAudio)** 后端（支持 TVBR / CVBR / CBR / ABR / HE-AAC、归一化、限制器、低通、增益、DRC、封面复制，非原生格式自动通过 FFmpeg 管道解码送入 qaac）；macOS 支持 `aac_at`。
- **视频**：支持 H.264、H.265、AV1、VP9、MPEG-4 与原样复制；启动时对本机显卡编码器做 1 帧实测，仅列出实际可用的硬件编码器（NVENC / QSV / AMF / VideoToolbox / VAAPI）；缩放时保留竖屏比例。
- **封装**：视频轨 + 多条音频轨 + 外挂字幕（SRT / ASS / VTT / SUP）无损封装至 MP4 / MKV / MOV / WebM / TS，可选保留原音轨与 `-shortest`。
- **拼接**：支持视频 / 音频拼接，可拖拽调整顺序；默认无损直拼，参数不一致时可开启重编码拼接。
- **常用辅助**：自定义预设、实时命令预览与复制、附加参数、单任务失败重试、完成后直达输出目录、深浅色与壁纸取色（Windows）。

## 外部依赖

### FFmpeg（必需）

程序按以下顺序查找 `ffmpeg`：

1. 设置中手动指定的目录
2. 程序同级的 `ffmpeg` 文件夹
3. 系统 `PATH`
4. 常见安装路径（`/usr/bin`、`/opt/homebrew/bin`、`C:\ffmpeg\bin` 等）

### qaac（可选，仅 Windows）

如需使用 Apple CoreAudio 编码 AAC，可将 `qaac64.exe` 及相关运行库放在程序同级 `qaac` 文件夹、系统 `PATH`、或直接在「设置 → 引擎」中指定目录。

## 开发与构建

```bash
flutter pub get
flutter test
flutter run -d windows   # 或 -d linux / -d macos
```

Windows 打包便携版：

```powershell
.\build_release.ps1
```

## 许可

本项目采用 [MIT + NO CLAUDE License (MITNC-1.0)](LICENSE) 协议发布（`LicenseRef-MITNC-1.0`）。FFmpeg 与 qaac 均作为外部程序调用，分别遵循其原有许可协议。
