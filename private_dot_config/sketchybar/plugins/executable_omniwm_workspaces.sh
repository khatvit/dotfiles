#!/usr/bin/env bash

export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"
CONFIG_DIR="${CONFIG_DIR:-$HOME/.config/sketchybar}"
source "$CONFIG_DIR/colors.sh"

OMNIWM_JSON="$(omniwmctl query workspaces \
  --fields number,display-name,layout,is-focused,is-visible,is-current,window-counts \
  --format json 2>/dev/null)"

if [ -z "$OMNIWM_JSON" ]; then
  ARGS=(--set omniwm.layout label="[offline]" label.color="$TEXT_DIM")
  for sid in 1 2 3 4 5 6 7 8 9 10; do
    ARGS+=(--set "omniwm.ws.$sid" drawing=off)
  done
  sketchybar "${ARGS[@]}"
  exit 0
fi

# Track which workspace numbers (1..10) are active/shown
SHOWN_LIST=""
FOCUSED_LAYOUT=""
ARGS=()

while IFS=$'\t' read -r num name layout focused visible current win_count; do
  [ -z "$num" ] && continue

  # Keep workspaces 1..10 mapped to our pre-registered items
  if [ "$num" -lt 1 ] || [ "$num" -gt 10 ] 2>/dev/null; then
    continue
  fi

  label_text="$num"
  if [ -n "$name" ] && [ "$name" != "null" ] && [ "$name" != "$num" ]; then
    label_text="$num:$name"
  fi

  if [ "$focused" = "true" ]; then
    FOCUSED_LAYOUT="$layout"
    SHOWN_LIST="$SHOWN_LIST $num "
    ARGS+=(--set "omniwm.ws.$num"
      drawing=on
      icon="$label_text"
      background.color="$WS_FOCUSED_BG"
      background.border_color="$WS_FOCUSED_BORDER"
      icon.color="$WS_FOCUSED_TEXT"
    )
  elif [ "$visible" = "true" ] || [ "$current" = "true" ]; then
    [ -z "$FOCUSED_LAYOUT" ] && FOCUSED_LAYOUT="$layout"
    SHOWN_LIST="$SHOWN_LIST $num "
    ARGS+=(--set "omniwm.ws.$num"
      drawing=on
      icon="$label_text"
      background.color="$WS_VISIBLE_BG"
      background.border_color="$WS_VISIBLE_BORDER"
      icon.color="$WS_VISIBLE_TEXT"
    )
  elif [ "${win_count:-0}" -gt 0 ] 2>/dev/null || [ "$num" -eq 1 ] || [ "$num" -eq 2 ]; then
    SHOWN_LIST="$SHOWN_LIST $num "
    ARGS+=(--set "omniwm.ws.$num"
      drawing=on
      icon="$label_text"
      background.color="$WS_INACTIVE_BG"
      background.border_color="$WS_INACTIVE_BORDER"
      icon.color="$WS_INACTIVE_TEXT"
    )
  fi
done < <(printf '%s' "$OMNIWM_JSON" | jq -r '
  (.result.payload.workspaces // .workspaces // [])
  | if type == "array" then . else [] end
  | .[]
  | [
      (.number // .id // ""),
      (.displayName // ."display-name" // .name // ""),
      (.layout // "default"),
      ((.isFocused // ."is-focused" // .focused // false) | tostring),
      ((.isVisible // ."is-visible" // .visible // false) | tostring),
      ((.isCurrent // ."is-current" // .current // false) | tostring),
      (
        (.counts.total // ."window-counts".total // .windowCounts.total // ."window-counts" // .windowCounts // 0)
        | if type == "number" then .
          elif type == "object" then (.total // .count // ((.tiled // 0) + (.floating // 0)))
          else 0 end
      )
    ]
  | @tsv
')

# Hide empty, inactive workspaces (swaybar behavior)
for sid in 1 2 3 4 5 6 7 8 9 10; do
  case "$SHOWN_LIST" in
    *" $sid "*) ;;
    *) ARGS+=(--set "omniwm.ws.$sid" drawing=off) ;;
  esac
done

if [ -n "$FOCUSED_LAYOUT" ] && [ "$FOCUSED_LAYOUT" != "null" ]; then
  ARGS+=(--set omniwm.layout label="[$FOCUSED_LAYOUT]" label.color="$TEXT_INACTIVE")
else
  ARGS+=(--set omniwm.layout label="[--]" label.color="$TEXT_DIM")
fi

sketchybar "${ARGS[@]}"
