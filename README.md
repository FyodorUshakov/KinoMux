# KinoMux

**简体中文** | [English](README_EN.md)

桌面端音视频转码、封装与拼接工具，外部调用 FFmpeg（Windows 下可选接入 qaac 编码 Apple AAC），支持 Windows / Linux / macOS，内置 6 种界面语言。

> [!NOTE]
> **平台测试说明**：作者手里只有 **Windows**，所以本项目也只在 Windows 上测过。macOS 和 Linux 的适配代码虽然已经写完，但它们在真机上能不能安分工作，目前全凭缘分与物理定律。macOS 还请各位自行上机验证——毕竟没有 Mac 的人很难与 macOS 达成和解；不过如果有人愿意赞助一台 MacBook Pro 或 Mac mini，作者很乐意立刻结束这种隔空相望的状态。非 Windows 平台遇到任何异常，欢迎提交 Issue 或 PR。

## 主要功能

- **音频**：支持 AAC、MP3、FLAC、ALAC、WAV、Opus、Vorbis；支持直接拖入视频提取音轨；Windows 下选择 AAC 时可切换 **qaac (CoreAudio)** 后端（支持 TVBR / CVBR / CBR / ABR / HE-AAC、归一化、限制器、低通、增益、DRC、封面复制，非原生格式自动通过 FFmpeg 管道解码送入 qaac）；macOS 支持 `aac_at`。
- **视频**：支持 H.264、H.265、AV1、VP9、MPEG-4 与原样复制；启动时对本机显卡编码器做 1 帧实测，仅列出实际可用的硬件编码器（NVENC / QSV / AMF / VideoToolbox / VAAPI）；缩放时保留竖屏比例。
- **封装**：视频轨 + 多条音频轨 + 外挂字幕（SRT / ASS / VTT / SUP）无损封装至 MP4 / MKV / MOV / WebM / TS，可选保留原音轨与 `-shortest`。
- **拼接**：支持视频 / 音频拼接，可拖拽调整顺序；默认无损直拼，参数不一致时可开启重编码拼接。
- **常用辅助**：自定义预设、实时命令预览与复制、附加参数、单任务失败重试、完成后直达输出目录、深浅色与壁纸取色（Windows）。

## 外部依赖

KinoMux 不内置编解码器，需要自行准备外部工具。

### 1. FFmpeg（必需，全平台）

#### 获取方式

- **Windows**
  - **直接下载**（来自 [FFmpeg 官网推荐构建](https://ffmpeg.org/download.html#build-windows)）：
    - [gyan.dev](https://www.gyan.dev/ffmpeg/builds/)：推荐下载 `ffmpeg-release-essentials.zip`（或 `ffmpeg-release-full.zip`）
    - [BtbN/FFmpeg-Builds](https://github.com/BtbN/FFmpeg-Builds/releases)：如 `ffmpeg-master-latest-win64-gpl.zip`
    - 解压后可执行文件位于压缩包内的 `bin\ffmpeg.exe`（若下载的是 `shared` 动态库版本，请保留 `bin` 目录下同级的全部 `.dll` 文件）。
  - **包管理器**（安装后会自动加入系统 `PATH`）：
    ```powershell
    winget install Gyan.FFmpeg
    # 或
    scoop install ffmpeg
    ```
- **macOS**
  - **推荐使用 [Homebrew](https://brew.sh/)**（自带 Apple AudioToolbox `aac_at` 支持）：
    ```bash
    brew install ffmpeg
    ```
  - 或前往 [FFmpeg 官网 macOS 静态构建](https://ffmpeg.org/download.html#build-mac) 下载独立二进制文件。
- **Linux**
  - **使用发行版包管理器**：
    ```bash
    # Debian / Ubuntu
    sudo apt install ffmpeg

    # Arch Linux
    sudo pacman -S ffmpeg

    # Fedora（需先启用 RPM Fusion）
    sudo dnf install ffmpeg
    ```
  - 或前往 [BtbN/FFmpeg-Builds](https://github.com/BtbN/FFmpeg-Builds/releases) / [FFmpeg 官网](https://ffmpeg.org/download.html#build-linux) 获取静态构建。

#### 如何让程序发现 FFmpeg

程序按以下优先级查找 `ffmpeg.exe`（Windows）或 `ffmpeg`（macOS / Linux），**满足任意一种方式即可**：

1. **软件内手动指定**（推荐，最直观）：打开 **「设置 → 引擎 → FFmpeg」**，选择**直接包含 `ffmpeg.exe` / `ffmpeg` 的目录**（例如解压后的 `bin` 文件夹，而不是外层压缩包文件夹），点击保存即可。
2. **放在程序同级目录**（便携用法）：在程序可执行文件同级新建 `ffmpeg` 文件夹并放入可执行文件（如 `KinoMux\ffmpeg\ffmpeg.exe`），或直接放在程序同级目录。
3. **系统 `PATH`**：通过 `winget` / `scoop` / `brew` / `apt` 等安装，或手动将包含 `ffmpeg` 的 `bin` 目录加入系统 `PATH`（修改环境变量后需重启程序）。
4. **自动扫描常见路径**：
   - **Windows**：`C:\ffmpeg\bin`、`C:\ffmpeg`、`E:\ffmpeg\bin`、`F:\ffmpeg\bin`，以及 `C:\`、`E:\`、`F:\` 根目录下名称含 `ffmpeg` 的文件夹及其 `bin` 子目录。
   - **macOS / Linux**：`/usr/bin`、`/usr/local/bin`、`/opt/homebrew/bin`、`/opt/ffmpeg/bin`、`/usr/local/ffmpeg/bin`。

---

### 2. qaac（可选，仅 Windows）

> **仅 Windows 平台支持并需要 qaac**，macOS 与 Linux 均用不到（macOS 可直接通过 FFmpeg 使用系统原生 `aac_at` 编码器；Linux 使用 FFmpeg 内置 AAC 编码器即可）。

#### 获取方式

1. **下载 qaac**：前往 [nu774/qaac Releases](https://github.com/nu774/qaac/releases) 下载最新版压缩包，解压其中的 **`x64`** 目录（程序固定查找 64 位版本 **`qaac64.exe`**）。
2. **准备 Apple CoreAudio 运行库（必需）**：`qaac64.exe` 依赖 Apple 的 `CoreAudioToolbox.dll` 等运行库，二选一即可：
   - 安装桌面版 [iTunes for Windows (64-bit)](https://www.apple.com/itunes/download/win64)（请使用官方桌面安装包，**不要**使用 Microsoft Store 商店版）；或
   - 不安装 iTunes，使用 [nu774/makeportable](https://github.com/nu774/makeportable) 脚本从 iTunes 安装包提取出 `QTfiles64` 文件夹，并与 `qaac64.exe` 放在同一目录（详见 [qaac 官方安装说明](https://github.com/nu774/qaac/wiki/Installation)）。

#### 如何让程序发现 qaac

程序会按以下顺序查找 `qaac64.exe`，并通过 `qaac64.exe --check` 验证 CoreAudio 运行库是否就绪：

1. **软件内手动指定**：打开 **「设置 → 引擎 → qaac (Windows)」**，选择包含 `qaac64.exe` 的目录并保存。
2. **放在程序同级目录**（便携用法）：在 `KinoMux.exe` 同级新建 `qaac` 文件夹并放入 `qaac64.exe`（若使用便携运行库，将 `QTfiles64` 文件夹一并放在 `qaac` 目录内，例如 `KinoMux\qaac\qaac64.exe` + `KinoMux\qaac\QTfiles64\`）；或直接放在 `KinoMux.exe` 同级目录。
3. **系统 `PATH`**。
4. **自动扫描常见路径**：`%LOCALAPPDATA%\qaac_engine`、`E:\qaac`、`C:\qaac`、`F:\qaac`。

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
