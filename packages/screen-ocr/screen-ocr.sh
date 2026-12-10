# Select a screen region.
region=$(slurp) || exit 0

# Create a temporary workspace.
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

# Capture the selected region.
grim -g "$region" "$tmp/capture.png"

# Recognize text locally.
ndlocr-lite \
  --sourceimg "$tmp/capture.png" \
  --output "$tmp/out"

# Copy the recognized text.
wl-copy <"$tmp/out/capture.txt"

notify-send "OCR" "Text copied to clipboard"
