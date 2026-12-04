#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../.."

arch=$(uname -m)
extra=()
case "$arch" in
  arm64)
    # Match the minimum deployment target of the upstream Apple Silicon build.
    python3 - <<'PY'
from pathlib import Path

substitutions = {
    "build.py": ("MACOSX_DEPLOYMENT_TARGET=10.14 cargo", "MACOSX_DEPLOYMENT_TARGET=12.3 cargo"),
    "flutter/macos/Podfile": ("platform :osx, '10.14'", "platform :osx, '12.3'"),
    "flutter/macos/Runner.xcodeproj/project.pbxproj": (
        "MACOSX_DEPLOYMENT_TARGET = 10.14;", "MACOSX_DEPLOYMENT_TARGET = 12.3;",
    ),
    "Cargo.toml": ('osx_minimum_system_version = "10.14"', 'osx_minimum_system_version = "12.3"'),
}
for name, (old, new) in substitutions.items():
    path = Path(name)
    content = path.read_text()
    if old not in content:
        raise SystemExit(f"Expected upstream deployment setting not found in {name}")
    path.write_text(content.replace(old, new))
PY
    export MACOSX_DEPLOYMENT_TARGET=12.3
    extra=(--screencapturekit)
    ;;
  x86_64) ;;
  *) printf 'Unsupported build architecture: %s\n' "$arch" >&2; exit 1 ;;
esac

python3 build.py --flutter --hwcodec --unix-file-copy-paste ${extra[@]+"${extra[@]}"}
app="flutter/build/macos/Build/Products/Release/RustDesk.app"
test -f "$app/Contents/MacOS/RustDesk"
lipo -verify_arch "$arch" "$app/Contents/MacOS/RustDesk"
test "$(/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "$app/Contents/Info.plist")" = do.com.fdlsolutions.quicksupport
