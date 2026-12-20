#!/usr/bin/env bash

export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"

PID_FILE="/tmp/sketchybar_omniwm_watch.pid"

if [ -f "$PID_FILE" ]; then
  OLD_PID="$(cat "$PID_FILE" 2>/dev/null)"
  if [ -n "$OLD_PID" ] && kill -0 "$OLD_PID" 2>/dev/null; then
    kill "$OLD_PID" 2>/dev/null || true
  fi
fi

echo "$$" > "$PID_FILE"

exec /opt/homebrew/bin/omniwmctl watch \
  focus,active-workspace,focused-monitor,windows-changed,display-changed,layout-changed \
  --reconnect \
  --exec /opt/homebrew/bin/sketchybar --trigger omniwm_update
