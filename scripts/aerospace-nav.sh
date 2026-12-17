#!/usr/bin/env bash
# Usage: aerospace-nav.sh <h|j|k|l>   called by AeroSpace on cmd-h/j/k/l
# A Ghostty window running tmux or nvim (title marked "[nav]") gets Ctrl-Option-<key>.
# Any other window gets a normal AeroSpace focus move.
export PATH="$PATH:/opt/homebrew/bin:/usr/local/bin"

key=${1:-}
case $key in
  h) direction=left ;;
  j) direction=down ;;
  k) direction=up ;;
  l) direction=right ;;
  *) exit 1 ;;
esac

window=$(aerospace list-windows --focused --format '%{app-bundle-id}|%{window-title}' 2>/dev/null)

if [[ $window == "com.mitchellh.ghostty|"*"[nav]"* ]]; then
  # Needs the macOS Automation permission (AeroSpace controlling Ghostty).
  # The timeout falls back to a window move when it is missing.
  osascript \
    -e 'with timeout of 2 seconds' \
    -e "tell application \"Ghostty\" to send key \"$key\" modifiers \"control,option\" to focused terminal of selected tab of front window" \
    -e 'end timeout' && exit 0
fi

aerospace focus "$direction"
