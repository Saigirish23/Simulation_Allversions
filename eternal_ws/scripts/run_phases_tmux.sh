#!/bin/bash
# Usage: ./run_phases_tmux.sh mapping|navigation

set -e
phase="$1"
if [[ -z "$phase" ]]; then
  echo "Usage: $0 mapping|navigation"
  exit 1
fi

session="scuttle_${phase}"
# Kill existing session if present
if tmux has-session -t "$session" 2>/dev/null; then
  tmux kill-session -t "$session"
fi

# Create session
tmux new-session -d -s "$session" -n Gazebo

if [[ "$phase" == "mapping" ]]; then
  tmux send-keys -t "$session:Gazebo" "cd ~/eternal_ws && source install/setup.bash && ros2 launch scuttle_gazebo_ros2 warehouse_launch.py" C-m
  tmux new-window -t "$session" -n SLAM
  tmux send-keys -t "$session:SLAM" "cd ~/eternal_ws && source install/setup.bash && ros2 launch scuttle_navigation2 online_async_launch.py" C-m
  tmux new-window -t "$session" -n Teleop
  tmux send-keys -t "$session:Teleop" "cd ~/eternal_ws && source install/setup.bash && ros2 run teleop_twist_keyboard teleop_twist_keyboard" C-m
  tmux new-window -t "$session" -n Geotag
  tmux send-keys -t "$session:Geotag" "cd ~/eternal_ws && source install/setup.bash && python3 src/scuttle_navigation2/launch/geotag_recorder.py" C-m
  tmux new-window -t "$session" -n RViz
  tmux send-keys -t "$session:RViz" "cd ~/eternal_ws && source install/setup.bash && rviz2 -d src/scuttle_navigation2/config/nav2_scuttle.rviz" C-m

elif [[ "$phase" == "navigation" ]]; then
  tmux send-keys -t "$session:Gazebo" "cd ~/eternal_ws && source install/setup.bash && ros2 launch scuttle_gazebo_ros2 warehouse_launch.py" C-m
  tmux new-window -t "$session" -n Localization
  tmux send-keys -t "$session:Localization" "cd ~/eternal_ws && source install/setup.bash && ros2 launch scuttle_navigation2 localization_launch.py map:=/home/b24me1066/eternal_ws/maps/warehouse_map.yaml" C-m
  tmux new-window -t "$session" -n RViz
  tmux send-keys -t "$session:RViz" "cd ~/eternal_ws && source install/setup.bash && rviz2 -d src/scuttle_navigation2/config/nav2_scuttle.rviz" C-m
  tmux new-window -t "$session" -n Nav
  tmux send-keys -t "$session:Nav" "cd ~/eternal_ws && source install/setup.bash && ros2 launch scuttle_navigation2 navigation_launch.py" C-m
  tmux new-window -t "$session" -n Waypoint
  tmux send-keys -t "$session:Waypoint" "cd ~/eternal_ws && source install/setup.bash && python3 ~/eternal_ws/src/scuttle_navigation2/launch/waypoint_navigator.py" C-m

else
  echo "Unknown phase: $phase"
  exit 2
fi

# Attach
tmux attach -t "$session"
