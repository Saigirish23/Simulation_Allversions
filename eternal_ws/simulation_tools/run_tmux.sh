#!/bin/bash
# Thin wrapper to call the tmux multi-window runner created earlier.
if [[ ! -x ~/eternal_ws/scripts/run_phases_tmux.sh ]]; then
  echo "tmux runner not found at ~/eternal_ws/scripts/run_phases_tmux.sh"
  echo "You can run that script directly or make it executable: chmod +x ~/eternal_ws/scripts/run_phases_tmux.sh"
  exit 1
fi

if [[ -z "$1" ]]; then
  echo "Usage: $0 mapping|navigation"
  exit 1
fi

~/eternal_ws/scripts/run_phases_tmux.sh "$1"
