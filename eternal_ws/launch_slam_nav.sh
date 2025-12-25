#!/bin/bash
# Launch SCUTTLE with obstacles and SLAM navigation

echo "=================================================="
echo "Starting SCUTTLE with Obstacles + SLAM Navigation"
echo "=================================================="
echo ""
echo "Step 1: Launching Gazebo with 2 cylinders..."
echo "Step 2: Starting SLAM Toolbox for mapping..."
echo "Step 3: Starting Nav2 for navigation..."
echo "Step 4: Opening RViz2 for visualization..."
echo ""
echo "Wait for all components to load (~10 seconds)"
echo ""

# Source the workspace
source /home/b24me1066/eternal_ws/install/setup.bash

# Launch Gazebo with robot and obstacles
ros2 launch scuttle_gazebo_ros2 empty_world_launch.py &
GAZEBO_PID=$!

# Wait for Gazebo to fully load
echo "Waiting for Gazebo to initialize..."
sleep 8

# Launch SLAM and Navigation
echo ""
echo "Starting SLAM Toolbox and Nav2..."
ros2 launch scuttle_gazebo_ros2 slam_navigation.launch.py

# Cleanup on exit
trap "kill $GAZEBO_PID 2>/dev/null" EXIT
