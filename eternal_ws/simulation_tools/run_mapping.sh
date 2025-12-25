#!/bin/bash
# Helper to start mapping phase. Some components run in background; interactive components are printed for manual launch.
set -e
cd ~/eternal_ws || exit 1
source install/setup.bash
mkdir -p log

echo "Starting Gazebo (background, logs/log_gazebo_mapping.txt)..."
nohup ros2 launch scuttle_gazebo_ros2 warehouse_launch.py > log/log_gazebo_mapping.txt 2>&1 &
GAZEBO_PID=$!

# Wait for Gazebo to initialize
sleep 8

echo "Starting SLAM Toolbox (background, logs/log_slam.txt)..."
nohup ros2 launch scuttle_navigation2 online_async_launch.py > log/log_slam.txt 2>&1 &
SLAM_PID=$!

echo "Starting geotag recorder (background, logs/log_geotag.txt)..."
nohup python3 src/scuttle_navigation2/launch/geotag_recorder.py > log/log_geotag.txt 2>&1 &
GEOTAG_PID=$!

echo "Interactive components (run in separate terminals or attach to tmux):"
echo "  ros2 run teleop_twist_keyboard teleop_twist_keyboard"
echo "  rviz2 -d src/scuttle_navigation2/config/nav2_scuttle.rviz"

echo "To stop background processes: kill $GAZEBO_PID $SLAM_PID $GEOTAG_PID"
