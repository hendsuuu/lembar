#!/usr/bin/env bash
# Builds the release APK from a short path. Windows limits many build tools to
# 260 characters per path, which a deeply nested project folder exceeds.
# Usage: tool/build_apk.sh <short work folder, e.g. C:/lembar-apk>
set -euo pipefail
cd "$(dirname "$0")/.."
work="$1"
mkdir -p "$work" dist
for item in android assets lib web; do
  rm -rf "${work:?}/$item"
  cp -r "$item" "$work/"
done
cp pubspec.yaml pubspec.lock analysis_options.yaml "$work/"
rm -f "$work/android/local.properties"
(cd "$work" && flutter build apk --release --target-platform android-arm64,android-arm)
cp "$work/build/app/outputs/flutter-apk/app-release.apk" dist/lembar.apk
