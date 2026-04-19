#!/bin/bash

# =========================
# 1st-Rodeo v1.1
# Lean Download + Prep Pipeline
# =========================

set -e  # Exit on error

# -------- CONFIG --------
BASE_DIR="$HOME/1st-Rodeo"
DOWNLOAD_DIR="$BASE_DIR/downloads"
OUTPUT_DIR="$BASE_DIR/output"
ARCHIVE_FILE="$BASE_DIR/archive.txt"

INPUT="$1"

mkdir -p "$DOWNLOAD_DIR" "$OUTPUT_DIR"

if [ -z "$INPUT" ]; then
  echo "❌ Usage: ./1st-rodeo.sh <youtube_url_or_playlist>"
  exit 1
fi

echo "🎬 1st-Rodeo starting..."

# -------- STEP 1: DOWNLOAD --------
yt-dlp \
  -f "bv*+ba/best" \
  --merge-output-format mp4 \
  --download-archive "$ARCHIVE_FILE" \
  --restrict-filenames \
  -o "$DOWNLOAD_DIR/%(upload_date)s_%(title)s.%(ext)s" \
  "$INPUT"

echo "📦 Download complete."

# -------- STEP 2: PROCESS --------
for file in "$DOWNLOAD_DIR"/*.mp4; do

  [ -e "$file" ] || continue  # skip if no files

  filename=$(basename "$file")
  cleanname="${filename%.*}"

  output_file="$OUTPUT_DIR/${cleanname}_processed.mp4"

  # Skip if already processed
  if [ -f "$output_file" ]; then
    echo "⏭️ Skipping (already processed): $cleanname"
    continue
  fi

  echo "⚙️ Processing: $cleanname"

  ffmpeg -y -i "$file" \
    -c:v libx264 \
    -preset veryfast \
    -crf 20 \
    -c:a aac \
    -b:a 160k \
    -movflags +faststart \
    "$output_file"

done

echo "✅ 1st-Rodeo complete."
echo "📁 Output: $OUTPUT_DIR"
