#!/bin/bash
set -e
cd "$(dirname "$0")"
chmod +x run_mapping.sh run_navigation.sh run_tmux.sh
if [[ -x ../scripts/run_phases_tmux.sh ]]; then
  chmod +x ../scripts/run_phases_tmux.sh
fi
echo "Permissions set."
