#!/usr/bin/env bash

CONFIG_DIR="${CONFIG_DIR:-$HOME/.config/sketchybar}"
source "$CONFIG_DIR/colors.sh"

BATT_INFO="$(pmset -g batt 2>/dev/null)"
PERCENTAGE="$(printf '%s\n' "$BATT_INFO" | grep -Eo '[0-9]+%' | head -1 | tr -d '%')"

if [ -z "$PERCENTAGE" ]; then
  sketchybar --set "$NAME" drawing=off
  exit 0
fi

CHARGING="$(printf '%s\n' "$BATT_INFO" | grep -E 'AC Power|charging')"
COLOR="$TEXT_ACTIVE"
SUFFIX=""

if [ -n "$CHARGING" ]; then
  if printf '%s\n' "$BATT_INFO" | grep -q 'charged;'; then
    SUFFIX=" AC"
  else
    SUFFIX=" CHR"
  fi
  COLOR="$STATUS_GOOD"
elif [ "$PERCENTAGE" -le 15 ]; then
  COLOR="$STATUS_CRIT"
elif [ "$PERCENTAGE" -le 30 ]; then
  COLOR="$STATUS_WARN"
fi

sketchybar --set "$NAME" drawing=on label="B: ${PERCENTAGE}%${SUFFIX}" label.color="$COLOR"
