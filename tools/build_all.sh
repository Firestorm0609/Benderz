#!/usr/bin/env bash
# Rebuild the .aseprite, previews and verification report from source.
set -euo pipefail
cd "$(dirname "$0")/.."

./lua src/main.lua --out=out/naruto_vs_yugi_ch1.aseprite
rm -rf build/gen_check
./lua tools/dump_frames.lua --frames=20,396,800,1085,1309
.venv/bin/python tools/make_previews.py \
  --ase out/naruto_vs_yugi_ch1.aseprite \
  --gif out/naruto_vs_yugi_ch1_preview.gif \
  --sheet out/naruto_vs_yugi_ch1_contact_sheet.png
.venv/bin/python tools/verify.py \
  --ase out/naruto_vs_yugi_ch1.aseprite \
  --gif out/naruto_vs_yugi_ch1_preview.gif \
  --sheet out/naruto_vs_yugi_ch1_contact_sheet.png \
  --gen-dir build/gen_check --report out/verification_report.json
