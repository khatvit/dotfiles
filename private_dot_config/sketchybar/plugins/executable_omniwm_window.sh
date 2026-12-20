#!/usr/bin/env bash

export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"
CONFIG_DIR="${CONFIG_DIR:-$HOME/.config/sketchybar}"
source "$CONFIG_DIR/colors.sh"

WIN_JSON="$(omniwmctl query focused-window --format json 2>/dev/null)"

LABEL=""

if [ -n "$WIN_JSON" ]; then
  IFS=$'\t' read -r app title mode fullscreen < <(printf '%s' "$WIN_JSON" | jq -r '
    (.result.payload.window // ."focused-window" // .focusedWindow // .window // .)
    | if type == "array" then .[0] else . end
    | if type == "object" then
        [
          ((.app | if type == "object" then .name else . end) // .appName // ""),
          (.title // ""),
          (.mode // ""),
          ((.isFullscreen // ."is-fullscreen" // false) | tostring)
        ]
      else ["", "", "", "false"] end
    | @tsv
  ')

  if [ -n "$app" ] && [ "$app" != "null" ]; then
    LABEL="$app"
    if [ -n "$title" ] && [ "$title" != "null" ] && [ "$title" != "$app" ]; then
      LABEL="$app — $title"
    fi
    if [ "$fullscreen" = "true" ]; then
      LABEL="[F] $LABEL"
    elif [ "$mode" = "float" ] || [ "$mode" = "floating" ]; then
      LABEL="[float] $LABEL"
    fi
  fi
fi

# Fallback to macOS front_app_switched INFO when OmniWM is offline or no window is focused
if [ -z "$LABEL" ] && [ -n "$INFO" ]; then
  LABEL="$INFO"
fi

if [ -n "$LABEL" ]; then
  sketchybar --set "$NAME" drawing=on label="$LABEL" label.color="$TEXT_ACTIVE"
else
  sketchybar --set "$NAME" drawing=on label="(desktop)" label.color="$TEXT_DIM"
fi
