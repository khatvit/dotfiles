#!/usr/bin/env bash

CONFIG_DIR="${CONFIG_DIR:-$HOME/.config/sketchybar}"
source "$CONFIG_DIR/colors.sh"

if [ "$SENDER" = "volume_change" ] && [ -n "$INFO" ]; then
  VOLUME="$INFO"
else
  VOLUME="$(osascript -e 'output volume of (get volume settings)' 2>/dev/null)"
fi

MUTED="$(osascript -e 'output muted of (get volume settings)' 2>/dev/null)"

if [ "$MUTED" = "true" ] || [ "${VOLUME:-0}" -eq 0 ] 2>/dev/null; then
  sketchybar --set "$NAME" label="V: MUTE" label.color="$TEXT_INACTIVE"
else
  sketchybar --set "$NAME" label="V: ${VOLUME}%" label.color="$TEXT_ACTIVE"
fi
