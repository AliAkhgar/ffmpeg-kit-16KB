# Android FFmpegKit Full-GPL Build (macOS)

This document defines the repeatable steps to build `ffmpeg-kit.aar` on macOS.

## Stable NDK Version

Use Android NDK `25.2.9519653` for this build.

## Step 1 (Required): One-Command Build

Run:

```bash
./scripts/build-android-full-gpl.sh
```

This script will:
- Install missing dependencies from `scripts/setup/macos-build-deps.txt` using `scripts/setup/install-macos-build-deps.sh`
- Run the full-gpl Android build command
- Print the final `.aar` output absolute path to the console

## Build Command Used

The exact build command executed by the helper script is:

```bash
./android.sh --full --enable-gpl --disable-lib-srt --disable-lib-openssl --disable-x86 --disable-x86-64
```

## Environment Notes

- `ANDROID_SDK_ROOT` defaults to `~/Library/Android/sdk` if not set.
- Recommended NDK path:

```bash
$ANDROID_SDK_ROOT/ndk/25.2.9519653
```

- If you set a different `ANDROID_NDK_ROOT`, the helper script warns and continues.
- If `ndk-build` binaries are not executable, the helper script fails early with a clear error.

## Dependency Management

- Dependency list file: `scripts/setup/macos-build-deps.txt`
- Installer script: `scripts/setup/install-macos-build-deps.sh`

Install dependencies only:

```bash
./scripts/setup/install-macos-build-deps.sh
```

Dry run:

```bash
./scripts/setup/install-macos-build-deps.sh --dry-run
```

## Output

Expected output AAR:

```text
prebuilt/bundle-android-aar/ffmpeg-kit/ffmpeg-kit.aar
```
