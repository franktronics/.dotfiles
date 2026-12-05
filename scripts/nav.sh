#!/usr/bin/env bash
# Usage: nav.sh <l|d|u|r> [tmux-pane-id]   move to the neighbouring pane, or window at an edge
#        nav.sh --window <l|d|u|r>         move window focus on this machine
# Over SSH, window focus is moved on the machine the client connected from.
export PATH="$PATH:/opt/homebrew/bin:/usr/local/bin:/usr/bin"

# SSH aliases of the machines that can be called back
HOSTS=(mac tour)

window_only=
if [[ ${1:-} == --window ]]; then
  window_only=1
  shift
fi
dir=${1:-}
pane=${2:-}

case $dir in
  l) name=left side=left flag=-L ;;
  d) name=down side=bottom flag=-D ;;
  u) name=up side=top flag=-U ;;
  r) name=right side=right flag=-R ;;
  *) exit 1 ;;
esac

focus_local() {
  if [[ $(uname) == Darwin ]]; then
    command -v aerospace >/dev/null 2>&1 && aerospace focus "$name" >/dev/null 2>&1
  else
    command -v hyprctl >/dev/null 2>&1 &&
      XDG_RUNTIME_DIR=${XDG_RUNTIME_DIR:-/run/user/$(id -u)} \
        hyprctl -i 0 dispatch "hl.dsp.focus({ direction = \"$dir\" })" >/dev/null 2>&1
  fi
}

# Address of the SSH client using this pane, empty when local
client_address() {
  local value
  if [[ -n $pane ]]; then
    # The tmux server environment can be stale, so ask the session
    value=$(tmux show-environment -t "$pane" SSH_CONNECTION 2>/dev/null)
    [[ $value == SSH_CONNECTION=* ]] && value=${value#*=} || value=
  else
    value=${SSH_CONNECTION:-}
  fi
  printf '%s' "${value%% *}"
}

focus_window() {
  local address host
  address=$(client_address)
  if [[ -z $address ]]; then
    focus_local
    return
  fi
  for host in "${HOSTS[@]}"; do
    [[ $(ssh -G "$host" | awk '$1 == "hostname" { print $2 }') == "$address" ]] || continue
    ssh -o BatchMode=yes -o ConnectTimeout=3 \
      -o ControlMaster=auto -o ControlPath="$HOME/.ssh/nav-%C" -o ControlPersist=10m \
      "$host" "~/.config/nvim/scripts/nav.sh --window $dir" >/dev/null 2>&1
    return
  done
  return 1
}

if [[ -n $window_only ]]; then
  focus_local
elif [[ -z $pane ]]; then
  focus_window
elif [[ $(tmux display-message -p -t "$pane" "#{pane_at_$side}") != 1 ]] || ! focus_window; then
  tmux select-pane -t "$pane" "$flag"
fi
exit 0
