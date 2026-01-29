#!/usr/bin/env bash

set -euo pipefail

if [ "$#" -ne 2 ]; then
    echo "Usage: run-allfontsgen <fonts_dir> <out_dir>"
    exit 1
fi

FONTS_DIR="$(realpath "$1")"
OUT_DIR="$(realpath "$2")"

# 校验
if [ ! -d "$FONTS_DIR" ]; then
    echo "Error: fonts directory not found: $FONTS_DIR"
    exit 1
fi

# 清空并重建输出目录
rm -rf "$OUT_DIR/*"
mkdir -p \
    "$OUT_DIR/x2t" \
    "$OUT_DIR/fonts" \
    "$OUT_DIR/font_thumbs"

echo "[INFO] Fonts dir : $FONTS_DIR"
echo "[INFO] Output dir: $OUT_DIR"

# 关键：确保 lib 在 LD_LIBRARY_PATH 中
export LD_LIBRARY_PATH="/opt/allfontsgen/lib:${LD_LIBRARY_PATH:-}"

# 执行 allfontsgen
exec /opt/allfontsgen/allfontsgen \
    --use-system=false \
    --input="$FONTS_DIR" \
    --allfonts="$OUT_DIR/x2t/AllFonts.js" \
    --allfonts-web="$OUT_DIR/AllFonts.js" \
    --selection="$OUT_DIR/font_selection.bin" \
    --output-web="$OUT_DIR/fonts" \
    --images="$OUT_DIR/font_thumbs"

