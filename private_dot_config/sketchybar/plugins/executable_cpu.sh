#!/usr/bin/env bash

CONFIG_DIR="${CONFIG_DIR:-$HOME/.config/sketchybar}"
source "$CONFIG_DIR/colors.sh"

CORES="$(sysctl -n hw.ncpu 2>/dev/null || echo 1)"
CPU="$(ps -A -o %cpu | awk -v cores="$CORES" '{s+=$1} END {printf "%.0f", s/cores}')"

COLOR="$TEXT_ACTIVE"
if [ "$CPU" -ge 90 ] 2>/dev/null; then
  COLOR="$STATUS_CRIT"
elif [ "$CPU" -ge 70 ] 2>/dev/null; then
  COLOR="$STATUS_WARN"
fi

sketchybar --set "$NAME" label="CPU: ${CPU}%" label.color="$COLOR"
