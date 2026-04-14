#!/usr/bin/env bash

set -euo pipefail

if [[ "$(uname -s)" != "Darwin" ]]; then
  echo "This installer currently supports macOS only."
  exit 1
fi

if ! command -v brew >/dev/null 2>&1; then
  echo "Homebrew is required but was not found."
  echo "Install it from: https://brew.sh"
  exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEPS_FILE="${SCRIPT_DIR}/macos-build-deps.txt"
DRY_RUN=0

if [[ "${1:-}" == "--dry-run" ]]; then
  DRY_RUN=1
fi

if [[ ! -f "${DEPS_FILE}" ]]; then
  echo "Dependency file not found: ${DEPS_FILE}"
  exit 1
fi

missing=()
while IFS= read -r raw_line || [[ -n "${raw_line}" ]]; do
  line="$(echo "${raw_line}" | sed 's/#.*$//' | xargs)"
  [[ -z "${line}" ]] && continue

  if brew list --versions "${line}" >/dev/null 2>&1; then
    echo "already installed: ${line}"
  else
    missing+=("${line}")
  fi
done < "${DEPS_FILE}"

if [[ ${#missing[@]} -eq 0 ]]; then
  echo "All required dependencies are already installed."
  exit 0
fi

echo "Missing dependencies: ${missing[*]}"
if [[ ${DRY_RUN} -eq 1 ]]; then
  echo "Dry run only. No packages were installed."
  exit 0
fi

for pkg in "${missing[@]}"; do
  echo "Installing: ${pkg}"
  brew install "${pkg}"
done

echo "Dependency installation completed."
