#!/usr/bin/env bash
# Records the preview video in Indonesian and English, and refreshes the video
# and pictures in docs. Needs ffmpeg.
# Usage: tool/preview/render.sh <work folder, e.g. C:/lembar-preview>
# A finished recording in the work folder is reused; delete the folder to start
# over.
set -euo pipefail
cd "$(dirname "$0")/../.."
work="$1"
mkdir -p "$work" docs

if [ ! -e "$work/recorded" ]; then
  PREVIEW_OUT="$work" flutter test tool/preview/preview.dart
  touch "$work/recorded"
fi
for lang in id en; do
  tool/preview/join.sh "$work/$lang" "$work/lembar-$lang.mp4"
done

cp "$work/lembar-id.mp4" docs/preview.mp4
ffmpeg -hide_banner -loglevel error -y -i docs/preview.mp4 -vf "fps=15,scale=800:-1:flags=lanczos" \
  -c:v libwebp_anim -quality 62 -compression_level 5 -loop 0 -an docs/preview.webp
for name in beranda catat analitik target gelap; do
  ffmpeg -hide_banner -loglevel error -y -i "$work/lembar-$name.png" -c:v libwebp -quality 86 "docs/$name.webp"
done
