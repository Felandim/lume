#!/bin/bash
set -eu
export XDG_RUNTIME_DIR="$(mktemp -d)"
export XDG_CONFIG_HOME="$XDG_RUNTIME_DIR/config" XDG_CACHE_HOME="$XDG_RUNTIME_DIR/cache" XDG_DATA_HOME="$XDG_RUNTIME_DIR/data"
gnome-shell --headless --no-x11 --wayland --wayland-display=lume-test --virtual-monitor 1280x900 --sm-disable > build/compositor.log 2>&1 &
pid=$!
trap 'kill "$pid" 2>/dev/null || true' EXIT
for i in {1..60}; do
    [[ -S "$XDG_RUNTIME_DIR/lume-test" ]] && break
    sleep 0.1
done
source env.sh
WAYLAND_DISPLAY=lume-test QT_QPA_PLATFORM=wayland QSG_INFO=1 timeout 20 build/check_timer interface
