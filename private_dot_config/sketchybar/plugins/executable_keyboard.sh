#!/usr/bin/env bash

CONFIG_DIR="${CONFIG_DIR:-$HOME/.config/sketchybar}"
source "$CONFIG_DIR/colors.sh"

LAYOUT="$(defaults read ~/Library/Preferences/com.apple.HIToolbox.plist AppleSelectedInputSources 2>/dev/null \
  | awk -F'= ' '/"KeyboardLayout Name"/{gsub(/[";]/, "", $2); gsub(/^[ \t]+|[ \t]+$/, "", $2); print $2; exit}')"

if [ -z "$LAYOUT" ]; then
  LAYOUT="$(defaults read ~/Library/Preferences/com.apple.HIToolbox.plist AppleSelectedInputSources 2>/dev/null \
    | awk -F'= ' '/"Input Mode"/{gsub(/[";]/, "", $2); sub(/^.*\./, "", $2); print $2; exit}')"
fi

case "$LAYOUT" in
  "U.S.") LAYOUT="US" ;;
  "Ukrainian"|"Ukrainian-PC") LAYOUT="UA" ;;
esac

if [ -n "$LAYOUT" ]; then
  sketchybar --set "$NAME" drawing=on label="KB: $LAYOUT" label.color="$TEXT_ACTIVE"
else
  sketchybar --set "$NAME" drawing=off
fi
