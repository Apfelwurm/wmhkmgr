#!/usr/bin/env bash
set -u

if [[ $# -lt 1 ]]; then
  echo "Usage: $0 <app-id>" >&2
  exit 1
fi

APP="$1"

# Detect session type and select tool accordingly.
# Trust XDG_SESSION_TYPE first; fall back to WAYLAND_DISPLAY only when unset.
# Checking WAYLAND_DISPLAY alone is unreliable: it can be non-empty even in an
# X11 session when a Wayland compositor is also available, causing kdotool to
# be chosen and finding zero X11 windows (→ spurious new instances launched).
_SESSION_TYPE="${XDG_SESSION_TYPE:-}"
if [[ -z "$_SESSION_TYPE" ]]; then
  [[ -n "${WAYLAND_DISPLAY:-}" ]] && _SESSION_TYPE="wayland" || _SESSION_TYPE="x11"
fi

if [[ "$_SESSION_TYPE" == "wayland" ]]; then
  TOOL="/home/volza/software/kdotool/target/release/kdotool"
  WINID_REGEX='^{[0-9a-fA-F-]+}$'
else
  TOOL="xdotool"
  WINID_REGEX='^[0-9]+$'
  # Hotkey managers often launch scripts with a stripped environment that lacks
  # DISPLAY; fall back to :0 so xdotool can reach the X server.
  export DISPLAY="${DISPLAY:-:0}"
fi

# Map logical app IDs to search patterns and commands
declare -A APP_SEARCH APP_CMD

#vscode
APP_SEARCH[vscode]="--class codium"
APP_CMD[vscode]="codium"

#brave
APP_SEARCH[brave]="--class brave"
APP_CMD[brave]="brave-browser"

#signal
APP_SEARCH[signal]="--class signal"
APP_CMD[signal]="signal-desktop"

#element
APP_SEARCH[element]="--class element"
APP_CMD[element]="element-desktop"

#threema
APP_SEARCH[threema]="--class threema"
APP_CMD[threema]="/usr/bin/flatpak run --branch=master --arch=x86_64 ch.threema.threema-work-desktop"


# Use explicit mapping if defined, otherwise use app name for both search and command
SEARCH_OPTS_STR=${APP_SEARCH[$APP]:-"--class $APP"}
CMD=${APP_CMD[$APP]:-"$APP"}

# Turn SEARCH_OPTS_STR into an array (splits on spaces).
# xdotool: prepend --onlyvisible to skip the internal/child X11 windows that
# Chromium-based apps (Brave, Chrome, …) register under the same WM_CLASS as
# the real window — without this, search returns 3+ IDs for a single window.
if [[ "$TOOL" == "xdotool" ]]; then
  read -r -a SEARCH_OPTS <<<"--onlyvisible $SEARCH_OPTS_STR"
else
  read -r -a SEARCH_OPTS <<<"$SEARCH_OPTS_STR"
fi

mapfile -t WINDOWS < <(
  ($TOOL search "${SEARCH_OPTS[@]}" 2>/dev/null || true) | awk -v re="$WINID_REGEX" '$0 ~ re'
)

NUM=${#WINDOWS[@]}

if (( NUM == 0 )); then
  nohup bash -c "$CMD" >/dev/null 2>&1 &
  exit 0
fi

ACTIVE=$(
  ($TOOL getactivewindow 2>/dev/null || true) | awk -v re="$WINID_REGEX" '$0 ~ re {print; exit}'
)

NEXT="${WINDOWS[0]}"

if [[ -n "${ACTIVE:-}" ]]; then
  for i in "${!WINDOWS[@]}"; do
    if [[ "${WINDOWS[$i]}" == "$ACTIVE" ]]; then
      NEXT="${WINDOWS[$(( (i + 1) % NUM ))]}"
      break
    fi
  done
fi

# --sync makes xdotool block until the WM confirms the window is active.
# Without it the call returns immediately and the window is often never visibly
# raised — this is the "nothing happens via hotkey" symptom on X11.
if [[ "$TOOL" == "xdotool" ]]; then
  $TOOL windowactivate --sync "$NEXT"
else
  $TOOL windowactivate "$NEXT"
fi
