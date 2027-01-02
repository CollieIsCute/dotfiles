#!/bin/bash
set -euo pipefail

case "${1:-}" in
left | down | up | right) direction="$1" ;;
*) exit 64 ;;
esac

# Floating windows need the monitor command when move fails.
aerospace eval "move --boundaries all-monitors-outer-frame $direction || move-node-to-monitor --focus-follows-window $direction"
# A separate call reads the window frame after AeroSpace updates the layout.
aerospace move-mouse window-lazy-center
