#!/usr/bin/env bash

set -euo pipefail

today=$(LC_TIME=C date '+%Y-%m-%d (%a)')
year=${today:0:4}
month=${today:0:7}

dir="$(xdg-user-dir PROJECTS)/notes/journal"
file="$dir/$year.md"

mkdir -p "$dir"

# Initialize the yearly note.
if [[ ! -f "$file" ]]; then
  printf '# %s\n' "$year" >"$file"
fi

# Update the journal only if today's entry or backlog is missing.
if ! grep -Fxq "### $today" "$file" ||
  ! grep -Fxq "## Backlog" "$file"; then

  tmp=$(mktemp "$dir/.journal.XXXXXX")
  trap 'rm -f "$tmp"' EXIT

  awk -v today="$today" -v month="$month" '
    function append_today() {
      if (!has_month) {
        printf "\n## %s\n", month
      }

      if (!has_today) {
        printf "\n### %s\n", today
        printf "\n#### Focus\n\n- \n"
        printf "\n#### Log\n\n- [ ] \n"
        printf "\n#### Dump\n\n- \n"
        printf "\n#### Reflection\n\n- \n"
        printf "\n#### Tomorrow\n\n- [ ] \n"
      }
    }

    $0 == "## " month {
      has_month = 1
    }

    $0 == "### " today {
      has_today = 1
    }

    $0 == "## Backlog" {
      has_backlog = 1
      append_today()
      print ""
    }

    { print }

    END {
      if (!has_backlog) {
        append_today()
        printf "\n## Backlog\n\n- [ ] \n"
      }
    }
  ' "$file" >"$tmp"

  mv "$tmp" "$file"
fi

cd "$dir/.."

# Open the journal in the preferred editor.
exec "${EDITOR:-vim}" "$file"
