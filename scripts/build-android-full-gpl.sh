#!/usr/bin/env bash

set -euo pipefail

if [[ "$(uname -s)" != "Darwin" ]]; then
  echo "This build helper currently supports macOS only."
  exit 1
fi

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
INSTALLER="${REPO_ROOT}/scripts/setup/install-macos-build-deps.sh"

if [[ ! -x "${INSTALLER}" ]]; then
  echo "Dependency installer is missing or not executable: ${INSTALLER}"
  exit 1
fi

echo "Step 1/3: Installing required build dependencies"
"${INSTALLER}"

if [[ -z "${ANDROID_SDK_ROOT:-}" ]]; then
  export ANDROID_SDK_ROOT="${HOME}/Library/Android/sdk"
fi

if [[ ! -d "${ANDROID_SDK_ROOT}" ]]; then
  echo "ANDROID_SDK_ROOT does not exist: ${ANDROID_SDK_ROOT}"
  exit 1
fi

RECOMMENDED_NDK="${ANDROID_SDK_ROOT}/ndk/25.2.9519653"

if [[ -z "${ANDROID_NDK_ROOT:-}" ]]; then
  export ANDROID_NDK_ROOT="${RECOMMENDED_NDK}"
fi
export ANDROID_NDK_HOME="${ANDROID_NDK_ROOT}"

if [[ "${ANDROID_NDK_ROOT}" != "${RECOMMENDED_NDK}" ]]; then
  echo "Warning: current ANDROID_NDK_ROOT is not the recommended path."
  echo "Current: ${ANDROID_NDK_ROOT}"
  echo "Recommended: ${RECOMMENDED_NDK}"
fi

if [[ ! -x "${ANDROID_NDK_ROOT}/ndk-build" ]]; then
  echo "NDK wrapper is not executable: ${ANDROID_NDK_ROOT}/ndk-build"
  exit 1
fi

if [[ ! -x "${ANDROID_NDK_ROOT}/build/ndk-build" ]]; then
  echo "NDK internal build tool is not executable: ${ANDROID_NDK_ROOT}/build/ndk-build"
  echo "Use stable NDK 25.2.9519653 or fix file permission."
  exit 1
fi

echo "Step 2/3: Building ffmpeg-kit full-gpl AAR (arm64-v8a + arm-v7a)"
cd "${REPO_ROOT}"
./android.sh --full --enable-gpl --disable-lib-srt --disable-lib-openssl --disable-x86 --disable-x86-64

echo "Step 3/3: Locating output AAR"
AAR_PATH="${REPO_ROOT}/prebuilt/bundle-android-aar/ffmpeg-kit/ffmpeg-kit.aar"
if [[ ! -f "${AAR_PATH}" ]]; then
  echo "Build completed but expected AAR not found at: ${AAR_PATH}"
  exit 1
fi

AAR_ABS_PATH="$(cd "$(dirname "${AAR_PATH}")" && pwd)/$(basename "${AAR_PATH}")"
echo "AAR output: ${AAR_ABS_PATH}"
