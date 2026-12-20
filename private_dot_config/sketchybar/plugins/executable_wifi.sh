#!/usr/bin/env bash

CONFIG_DIR="${CONFIG_DIR:-$HOME/.config/sketchybar}"
source "$CONFIG_DIR/colors.sh"

WIFI_DEV="$(networksetup -listallhardwareports 2>/dev/null | awk '/Wi-Fi|AirPort/{getline; print $2; exit}')"
WIFI_DEV="${WIFI_DEV:-en0}"

SSID="$(ipconfig getsummary "$WIFI_DEV" 2>/dev/null | awk -F ' : ' '/ SSID/{print $2; exit}')"
if [ -z "$SSID" ]; then
  SSID="$(networksetup -getairportnetwork "$WIFI_DEV" 2>/dev/null | sed -n 's/^Current Wi-Fi Network: //p')"
fi

IP_ADDR="$(ipconfig getifaddr "$WIFI_DEV" 2>/dev/null)"

if [ -n "$SSID" ] && [ "$SSID" != "<redacted>" ]; then
  sketchybar --set "$NAME" label="W: $SSID" label.color="$STATUS_GOOD"
elif [ -n "$IP_ADDR" ]; then
  sketchybar --set "$NAME" label="W: $IP_ADDR" label.color="$STATUS_GOOD"
else
  sketchybar --set "$NAME" label="W: down" label.color="$TEXT_DIM"
fi
