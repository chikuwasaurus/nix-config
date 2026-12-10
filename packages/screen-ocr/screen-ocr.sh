# Select a screen region.
region=$(slurp) || exit 0

# Capture and recognize the selected region.
if ! text=$(
  grim -g "$region" - |
    curl \
      --silent \
      --show-error \
      --fail \
      --max-time 60 \
      --noproxy '*' \
      --unix-socket "$XDG_RUNTIME_DIR/ndlocr-lite.sock" \
      --header "Content-Type: image/png" \
      --data-binary @- \
      http://localhost/ocr
); then
  notify-send -u critical "OCR" "Text recognition failed"
  exit 1
fi

# Preserve the clipboard when no text is recognized.
if [[ -z "$text" ]]; then
  notify-send "OCR" "No text recognized"
  exit 0
fi

# Copy the recognized text.
printf '%s' "$text" | wl-copy

notify-send "OCR" "Text copied to clipboard"
