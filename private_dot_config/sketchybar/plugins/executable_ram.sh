#!/usr/bin/env bash

CONFIG_DIR="${CONFIG_DIR:-$HOME/.config/sketchybar}"
source "$CONFIG_DIR/colors.sh"

RAM="$(memory_pressure 2>/dev/null | awk '/System-wide memory free percentage:/ {gsub("%","",$NF); printf "%.0f", 100 - $NF}')"

if [ -z "$RAM" ]; then
  sketchybar --set "$NAME" drawing=off
  exit 0
fi

COLOR="$TEXT_ACTIVE"
if [ "$RAM" -ge 90 ] 2>/dev/null; then
  COLOR="$STATUS_CRIT"
elif [ "$RAM" -ge 75 ] 2>/dev/null; then
  COLOR="$STATUS_WARN"
fi

sketchybar --set "$NAME" drawing=on label="RAM: ${RAM}%" label.color="$COLOR"
