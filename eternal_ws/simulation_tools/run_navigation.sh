#!/bin/bash
# Helper to start navigation phase. Some components run in background; interactive components are printed for manual launch.
set -e
cd ~/eternal_ws || exit 1
source install/setup.bash
mkdir -p log

echo "Starting Gazebo (background, logs/log_gazebo_nav.txt)..."
nohup ros2 launch scuttle_gazebo_ros2 warehouse_launch.py > log/log_gazebo_nav.txt 2>&1 &
GAZEBO_PID=$!

sleep 8

echo "Starting localization (map server + amcl) (background, logs/log_localization.txt)..."
nohup ros2 launch scuttle_navigation2 localization_launch.py map:=/home/b24me1066/eternal_ws/maps/warehouse_map.yaml > log/log_localization.txt 2>&1 &
LOCAL_PID=$!

echo "Starting Nav2 (background, logs/log_nav2.txt)..."
nohup ros2 launch scuttle_navigation2 navigation_launch.py > log/log_nav2.txt 2>&1 &
NAV_PID=$!

echo "Starting waypoint navigator (background, logs/log_waypoint.txt)..."
nohup python3 ~/eternal_ws/src/scuttle_navigation2/launch/waypoint_navigator.py > log/log_waypoint.txt 2>&1 &
WAY_PID=$!

echo "Interactive components (run in separate terminals or attach to tmux):"
echo "  rviz2 -d src/scuttle_navigation2/config/nav2_scuttle.rviz"

echo "To stop background processes: kill $GAZEBO_PID $LOCAL_PID $NAV_PID $WAY_PID"
