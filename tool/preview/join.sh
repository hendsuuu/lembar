#!/usr/bin/env bash
# Joins the recorded scenes into one video. Each scene slides in over the last
# frame of the one before it.
# Usage: tool/preview/join.sh <folder with the .mkv scenes> <result.mp4>
set -euo pipefail
scenes=("$1"/*.mkv)
overlap=0.12

inputs=() filter="" last="[base]" at=0
for i in "${!scenes[@]}"; do
  inputs+=(-i "${scenes[$i]}")
  length=$(ffprobe -v error -show_entries format=duration -of csv=p=0 "${scenes[$i]}" | tr -d '\r')
  if [ "$i" = 0 ]; then
    at=$(awk "BEGIN{print $length-$overlap}")
  else
    filter+="[$i:v]setpts=PTS-STARTPTS+$at/TB[s$i];$last[s$i]overlay=eof_action=repeat:format=gbrp[o$i];"
    last="[o$i]"
    at=$(awk "BEGIN{print $at+$length-$overlap}")
  fi
done
total=$(awk "BEGIN{print $at+$overlap}")

ffmpeg -hide_banner -loglevel error -y "${inputs[@]}" -filter_complex \
  "[0:v]tpad=stop_mode=clone:stop_duration=$total[base];$filter${last}scale=out_color_matrix=bt709:out_range=tv,format=yuv420p[out]" \
  -map "[out]" -t "$total" -c:v libx264 -preset slow -crf 23 -threads 6 \
  -colorspace bt709 -color_primaries bt709 -color_trc bt709 -color_range tv -movflags +faststart "$2"
