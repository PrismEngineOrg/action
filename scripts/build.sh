#!/usr/bin/env bash
set -euo pipefail

platform="$PRISM_PLATFORM"
root="$GITHUB_WORKSPACE"

echo "Running: prism build $platform"
prism build "$platform"

# CMake writes its platform folders with their engine-style casing while
# prismengine-cli projects use lower-case platform names. Normalize the latter
# so the upload path is predictable for every platform.
expected="$root/dist/$platform"
if [[ ! -d "$expected" ]] || ! find "$expected" -type f -print -quit 2>/dev/null | grep -q .; then
  case "$platform" in
    desktop) legacy=Desktop ;;
    android) legacy=Android ;;
    ios) legacy=iOS ;;
    3ds) legacy=3DS ;;
    nds) legacy=NDS ;;
    gamecube) legacy=GameCube ;;
    wii) legacy=Wii ;;
    wiiu) legacy=WiiU ;;
    switch) legacy=Switch ;;
  esac
  if [[ -d "$root/dist/$legacy" ]]; then
    mkdir -p "$expected"
    cp -R "$root/dist/$legacy/." "$expected/"
  fi
fi

if [[ ! -d "$expected" ]] || ! find "$expected" -type f -print -quit | grep -q .; then
  echo "prism build $platform produced no files in dist/$platform." >&2
  echo 'Current dist contents:' >&2
  find "$root/dist" -maxdepth 3 -type f -print >&2 2>/dev/null || true
  exit 1
fi

echo "Platform output ready: $expected"
