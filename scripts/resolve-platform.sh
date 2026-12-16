#!/usr/bin/env bash
set -euo pipefail

platform="${PRISM_PLATFORM,,}"
case "$platform" in
  desktop|android|ios|3ds|nds|gamecube|wii|wiiu|switch) ;;
  *)
    echo "Unsupported Prism platform '$PRISM_PLATFORM'. Choose desktop, android, ios, 3ds, nds, gamecube, wii, wiiu, or switch." >&2
    exit 2
    ;;
esac

if [[ "$platform" == ios && "${RUNNER_OS:-}" != macOS ]]; then
  echo 'iOS builds must run on a macOS GitHub runner.' >&2
  exit 2
fi

backend="$platform"
case "$platform" in
  desktop) backend=Desktop ;;
  android) backend=Android ;;
  ios) backend=iOS ;;
  3ds) backend=3DS ;;
  nds) backend=NDS ;;
  gamecube) backend=GameCube ;;
  wii) backend=Wii ;;
  wiiu) backend=WiiU ;;
  switch) backend=Switch ;;
esac

if [[ ! -f "$GITHUB_WORKSPACE/Platforms/$backend/CMakeLists.txt" ]]; then
  echo "The $platform backend is missing from this checkout." >&2
  exit 2
fi

printf 'platform=%s\n' "$platform" >> "$GITHUB_OUTPUT"
echo "Building PrismEngine $platform on ${RUNNER_OS:-unknown}"
