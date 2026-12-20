#!/usr/bin/env bash

export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"
CONFIG_DIR="${CONFIG_DIR:-$HOME/.config/sketchybar}"
source "$CONFIG_DIR/colors.sh"

# Hide when switching to a non-Kitty app
if [ "$SENDER" = "front_app_switched" ] && [ -n "$INFO" ] && [ "$INFO" != "kitty" ]; then
  sketchybar --set "$NAME" drawing=off
  exit 0
fi

# Check current frontmost app if not triggered directly by kitty_tab_change
if [ "$SENDER" != "kitty_tab_change" ]; then
  FRONT_APP="${INFO:-$(osascript -e 'tell application "System Events" to get name of first application process whose frontmost is true' 2>/dev/null)}"
  if [ "$FRONT_APP" != "kitty" ]; then
    sketchybar --set "$NAME" drawing=off
    exit 0
  fi
fi

TAB_TITLE="$KITTY_TAB"

# Fallback to kitty remote control socket (e.g. on initial load / app switch)
if [ -z "$TAB_TITLE" ]; then
  for sock in /tmp/kitty-*; do
    [ -S "$sock" ] || continue
    TAB_TITLE="$(kitty @ --to "unix:$sock" ls 2>/dev/null | jq -r '
      (map(select(.is_focused)) | .[0] // .[0])
      | .tabs[] | select(.is_active) | .title // empty
    ' 2>/dev/null | head -n 1)"
    [ -n "$TAB_TITLE" ] && break
  done
fi

if [ -n "$TAB_TITLE" ]; then
  sketchybar --set "$NAME" drawing=on label="$TAB_TITLE" label.color="$TEXT_ACTIVE"
else
  sketchybar --set "$NAME" drawing=off
fi
