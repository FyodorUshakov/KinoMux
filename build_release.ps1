$ErrorActionPreference = 'Stop'

$ver = (Select-String -Path pubspec.yaml -Pattern '^version:\s*([^\s+]+)').Matches[0].Groups[1].Value
Write-Host "Building KinoMux v$ver (Windows x64)..."

flutter pub get
flutter build windows --release

$releaseDir = "build\windows\x64\runner\Release"
$distRoot = "dist"
$portableDir = Join-Path $distRoot "KinoMux"
$zipPath = Join-Path $distRoot "KinoMux_v${ver}_portable.zip"

if (Test-Path $portableDir) { Remove-Item -Recurse -Force $portableDir }
if (Test-Path $zipPath) { Remove-Item -Force $zipPath }
New-Item -ItemType Directory -Force -Path $portableDir | Out-Null

Copy-Item -Recurse -Force "$releaseDir\*" $portableDir
Compress-Archive -Path "$portableDir\*" -DestinationPath $zipPath

Write-Host "Done: $zipPath"
