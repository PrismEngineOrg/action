#!/usr/bin/env bash
set -euo pipefail

# DevkitPro's official Docker images already provide DEVKITPRO and the requested
# console toolchain. Native runners use the official host-specific installer.
if [[ -n "${DEVKITPRO:-}" && -d "$DEVKITPRO" ]]; then
  echo "Using existing DevkitPro installation at $DEVKITPRO"
  exit 0
fi

case "$PRISM_PLATFORM" in
  3ds|nds) package=devkitarm ;;
  wii|gamecube|wiiu) package=devkitppc ;;
  switch) package=devkita64 ;;
  *) echo "No DevkitPro package is required for $PRISM_PLATFORM"; exit 0 ;;
esac

case "${RUNNER_OS:-$(uname -s)}" in
  Windows)
    pwsh -NoProfile -ExecutionPolicy Bypass -File "$GITHUB_ACTION_PATH/scripts/install-devkitpro-windows.ps1"
    ;;
  Linux)
    if command -v dkp-pacman >/dev/null 2>&1; then
      pacman=dkp-pacman
    else
      bootstrap="${RUNNER_TEMP:-/tmp}/install-devkitpro-pacman"
      curl --fail --location --silent --show-error https://apt.devkitpro.org/install-devkitpro-pacman --output "$bootstrap"
      sudo bash "$bootstrap"
      if command -v dkp-pacman >/dev/null 2>&1; then
        pacman=dkp-pacman
      else
        pacman=/opt/devkitpro/pacman/bin/dkp-pacman
      fi
    fi
    case "$PRISM_PLATFORM" in
      3ds) group=3ds-dev ;;
      nds) group=nds-dev ;;
      wii) group=wii-dev ;;
      gamecube) group=gamecube-dev ;;
      wiiu) group=wiiu-dev ;;
      switch) group=switch-dev ;;
    esac
    sudo "$pacman" -S --noconfirm --needed "$group"
    ;;
  macOS)
    release_json="${RUNNER_TEMP:-/tmp}/devkitpro-release.json"
    curl --fail --location --silent --show-error https://api.github.com/repos/devkitPro/pacman/releases/latest --output "$release_json"
    pkg_url="$(python3 -c 'import json,sys; d=json.load(open(sys.argv[1])); print(next(a["browser_download_url"] for a in d["assets"] if a["name"].endswith("installer.pkg")))' "$release_json")"
    pkg_path="${RUNNER_TEMP:-/tmp}/devkitpro-pacman.pkg"
    curl --fail --location --silent --show-error "$pkg_url" --output "$pkg_path"
    sudo installer -pkg "$pkg_path" -target /
    case "$PRISM_PLATFORM" in
      3ds) group=3ds-dev ;;
      nds) group=nds-dev ;;
      wii) group=wii-dev ;;
      gamecube) group=gamecube-dev ;;
      wiiu) group=wiiu-dev ;;
      switch) group=switch-dev ;;
    esac
    sudo /opt/devkitpro/pacman/bin/dkp-pacman -S --noconfirm --needed "$group"
    ;;
  *) echo "Unsupported DevkitPro host: ${RUNNER_OS:-$(uname -s)}" >&2; exit 2 ;;
esac

if [[ "${RUNNER_OS:-}" == Linux || "${RUNNER_OS:-}" == macOS ]]; then
  {
    echo 'DEVKITPRO=/opt/devkitpro'
    echo 'DEVKITARM=/opt/devkitpro/devkitARM'
    echo 'DEVKITPPC=/opt/devkitpro/devkitPPC'
    echo 'DEVKITA64=/opt/devkitpro/devkitA64'
  } >> "$GITHUB_ENV"
fi

echo 'DevkitPro install step finished.'
