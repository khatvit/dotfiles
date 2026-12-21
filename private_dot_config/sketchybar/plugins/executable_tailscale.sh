#!/usr/bin/env bash

export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"
CONFIG_DIR="${CONFIG_DIR:-$HOME/.config/sketchybar}"
source "$CONFIG_DIR/colors.sh"

TS_JSON="$(tailscale status --json 2>/dev/null)"
if [ -z "$TS_JSON" ]; then
  sketchybar --set "$NAME" drawing=off
  exit 0
fi

IFS=$'\t' read -r state online exit_online < <(printf '%s' "$TS_JSON" | jq -r '[
  (.BackendState // ""),
  ((.Self.Online // false) | tostring),
  ((.ExitNodeStatus.Online // false) | tostring)
] | @tsv' 2>/dev/null)

if [ "$state" = "Running" ] && [ "$online" = "true" ]; then
  if [ "$exit_online" = "true" ]; then
    sketchybar --set "$NAME" drawing=on label="TS: EXIT" label.color="$STATUS_GOOD"
  else
    sketchybar --set "$NAME" drawing=on label="TS: ON" label.color="$STATUS_GOOD"
  fi
elif [ "$state" = "Starting" ] || [ "$state" = "Running" ]; then
  sketchybar --set "$NAME" drawing=on label="TS: ..." label.color="$STATUS_WARN"
else
  sketchybar --set "$NAME" drawing=on label="TS: OFF" label.color="$TEXT_DIM"
fi
