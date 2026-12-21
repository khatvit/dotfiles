#!/usr/bin/env bash

CONFIG_DIR="${CONFIG_DIR:-$HOME/.config/sketchybar}"
source "$CONFIG_DIR/colors.sh"

STATUS_LABEL="$(lsappinfo info -only StatusLabel "Telegram" 2>/dev/null)"
COUNT="$(printf '%s' "$STATUS_LABEL" | sed -n 's/.*"label"="\([^"]*\)".*/\1/p')"

if [ -n "$COUNT" ] && [ "$COUNT" != "0" ]; then
  sketchybar --set "$NAME" drawing=on label="TG: $COUNT" label.color="$STATUS_WARN"
else
  sketchybar --set "$NAME" drawing=off
fi
