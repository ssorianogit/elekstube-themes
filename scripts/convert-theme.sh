#!/usr/bin/env bash
# Convert ten digit images (0.png .. 9.png) into the BMP files EleksTubeHAX reads:
# BMP version 3, 135x240, 24-bit, uncompressed. Needs ImageMagick 7 (`magick`).
set -euo pipefail

[ $# -eq 2 ] || { echo "usage: $0 SRC_DIR OUT_DIR" >&2; exit 2; }
src=$1
out=$2
mkdir -p "$out"

for i in 0 1 2 3 4 5 6 7 8 9; do
  [ -f "$src/$i.png" ] || { echo "missing $src/$i.png" >&2; exit 1; }
  magick "$src/$i.png" -resize 135x240^ -gravity center -extent 135x240 \
    -type TrueColor -define bmp:format=bmp3 "BMP3:$out/$i.bmp"
done

magick identify -format "%f: %wx%h, %[type], %[bit-depth]-bit, compression=%C\n" "$out"/*.bmp
