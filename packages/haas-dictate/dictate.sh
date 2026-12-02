#!/usr/bin/env bash

set -euo pipefail

umask 077

state_dir="${XDG_RUNTIME_DIR:?}/haas-dictation"
config_dir="${XDG_CONFIG_HOME:-$HOME/.config}/haas"
pid_file="$state_dir/recording.pid"
keywords_file="$config_dir/keywords.txt"

mkdir -p "$state_dir"

is_recording() {
  local pid

  [[ -s "$pid_file" ]] || return 1
  read -r pid <"$pid_file" || return 1

  [[ "$pid" =~ ^[1-9][0-9]*$ ]] || return 1
  [[ -r "/proc/$pid/comm" ]] || return 1

  case "$(cat "/proc/$pid/comm")" in
  pw-record | pw-cat)
    kill -0 "$pid" 2>/dev/null
    ;;
  *)
    return 1
    ;;
  esac
}

start() {
  # Prevent concurrent dictation sessions.
  exec 9>"$state_dir/lock"
  flock -n 9 || return 0

  rm -f "$pid_file"

  local args=(
    --device gpu
    --format text
    --vad silero-vad
    --rate 16000
    --min-silence-duration-ms 350
  )

  # Load the custom vocabulary for each session.
  if [[ -s "$keywords_file" ]]; then
    args+=(
      --keywords "$(cat "$keywords_file")"
      --keywords-alpha 2
    )
  fi

  # Stream raw PCM audio from PipeWire.
  exec {audio_fd}< <(
    exec pw-record \
      --raw \
      --rate 16000 \
      --channels 1 \
      --format s16 \
      --latency 20ms \
      - 9>&-
  )

  recorder_pid=$!

  # Clean up the recorder and session state.
  cleanup() {
    kill -TERM "$recorder_pid" 2>/dev/null || true
    exec {audio_fd}<&-
    wait "$recorder_pid" 2>/dev/null || true
    rm -f "$pid_file"
  }

  trap cleanup EXIT
  trap 'exit 130' INT
  trap 'exit 143' TERM

  printf '%s\n' "$recorder_pid" >"$pid_file"

  # Transcribe and inject each finalized utterance.
  if ! speech asr haas-ja-v1.0 "${args[@]}" - \
    <&"$audio_fd" 9>&- |
    while IFS= read -r text; do
      [[ -n "$text" ]] || continue

      # Fall back to the clipboard if text injection fails.
      if ! wtype -- "$text"; then
        printf '%s' "$text" | wl-copy
        notify-send "Haas" "Utterance copied to clipboard."
      fi
    done 9>&-; then
    notify-send "Haas" "Streaming transcription failed."
    return 1
  fi
}

stop() {
  # Stop audio capture and let ASR finish processing.
  is_recording || return 0

  local pid
  read -r pid <"$pid_file"

  kill -TERM "$pid" 2>/dev/null || true
}

toggle() {
  # Toggle between recording and idle states.
  if is_recording; then
    stop
  else
    start
  fi
}

status() {
  # Report the current recording state.
  if is_recording; then
    printf 'recording\n'
  else
    printf 'idle\n'
  fi
}

case "${1:-}" in
start)
  start
  ;;
stop)
  stop
  ;;
toggle)
  toggle
  ;;
status)
  status
  ;;
*)
  printf 'Usage: haas-dictate {start|stop|toggle|status}\n' >&2
  exit 1
  ;;
esac
