#!/usr/bin/env bash

set -euo pipefail

today=$(LC_TIME=C date '+%Y-%m-%d (%a)')
year=${today:0:4}
month=${today:0:7}

dir="$HOME/Developer/notes/journal"
file="$dir/$year.md"

mkdir -p "$dir"

# Initialize the yearly note.
if [[ ! -f "$file" ]]; then
  printf '# %s\n' "$year" >"$file"
fi

# Append the current month if missing.
if ! grep -Fxq "## $month" "$file"; then
  printf '\n## %s\n' "$month" >>"$file"
fi

# Append the current date if missing.
if ! grep -Fxq "### $today" "$file"; then
  printf '\n### %s\n\n' "$today" >>"$file"
fi

cd "$dir/.."
# Open the journal in the preferred editor.
exec "${EDITOR:-vim}" "$file"
