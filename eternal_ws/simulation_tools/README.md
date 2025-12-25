simulation_tools

This folder contains helper scripts to run the SCUTTLE Gazebo mapping and navigation phases.

Quick steps

1. Make scripts executable:

   chmod +x ~/eternal_ws/simulation_tools/setup_permissions.sh
   ~/eternal_ws/simulation_tools/setup_permissions.sh

2. Start mapping (recommended: use tmux):

   # tmux-managed mapping session (preferred)
   ~/eternal_ws/scripts/run_phases_tmux.sh mapping

   # or run the helper which runs background processes where possible
   ~/eternal_ws/simulation_tools/run_mapping.sh

3. Start navigation:

   # tmux-managed navigation session
   ~/eternal_ws/scripts/run_phases_tmux.sh navigation

   # or run the helper
   ~/eternal_ws/simulation_tools/run_navigation.sh

Notes

- `teleop_twist_keyboard` and `rviz2` are interactive: run them in a terminal (or attach to the tmux window) so you can provide keyboard input and view GUI.
- The helper scripts redirect logs to `~/eternal_ws/log/` when possible.
- If you prefer a single-window approach, use the tmux script at `~/eternal_ws/scripts/run_phases_tmux.sh` (it was created previously).