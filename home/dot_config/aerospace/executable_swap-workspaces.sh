#!/bin/bash
set -euo pipefail

case "${1:-}" in
left | down | up | right) direction="$1" ;;
*) exit 64 ;;
esac

# Ignore repeated key presses while a swap is in progress.
lock_dir="${TMPDIR:-/tmp}/aerospace-swap-workspaces.lock"
mkdir "$lock_dir" 2>/dev/null || exit 0
trap 'rmdir "$lock_dir" 2>/dev/null || true' EXIT
trap exit HUP INT TERM

numbered_workspace='^([1-9]|10)$'
info='%{workspace-root-container-layout}%{tab}%{workspace}'
IFS=$'\t' read -r source_layout source_workspace < <(aerospace echo -- "$info")
[[ "$source_workspace" =~ $numbered_workspace ]] || exit 0

# An empty workspace has no focused window ID.
IFS=$'\t' read -r target_window target_layout target_workspace < <(
  aerospace eval "focus-monitor $direction && (echo -- %{window-id}%{tab}$info || echo -- none%{tab}$info)"
) || exit 0
[[ "$target_workspace" =~ $numbered_workspace ]] || {
  aerospace workspace "$source_workspace"
  exit 0
}

# Collect both sets of window IDs before moving either set.
move='move-node-to-workspace --window-id %{window-id}'
moves=$(aerospace eval "list-windows --workspace $source_workspace --format '$move $target_workspace;' && \
  list-windows --workspace $target_workspace --format '$move $source_workspace;'")

focus="workspace $source_workspace"
if [[ "$target_window" != none ]]; then
  focus="focus --window-id $target_window || $focus"
fi
aerospace eval "$moves layout --workspace $source_workspace --root $target_layout;
  layout --workspace $target_workspace --root $source_layout;
  $focus"

# Wait for the new layout before moving the pointer.
aerospace eval 'move-mouse window-force-center || move-mouse monitor-lazy-center'
