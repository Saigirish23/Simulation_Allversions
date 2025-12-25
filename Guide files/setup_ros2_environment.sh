#!/bin/bash
# ROS2 Foxy Environment Setup for eternal_ws
# This script sets up a clean ROS2 environment without ROS1 contamination

# CRITICAL: Ensure NO ROS1 environment is sourced
# Check for ROS1 contamination
if [ -n "$ROS_DISTRO" ] && [ "$ROS_DISTRO" != "foxy" ]; then
    echo "ERROR: ROS1 or other ROS distro detected: $ROS_DISTRO"
    echo "Please start a fresh terminal and do NOT source ROS1 setup files"
    return 1
fi

# Source ROS2 Foxy
echo "Sourcing ROS2 Foxy..."
source /opt/ros/foxy/setup.bash

# Source workspace overlay
if [ -f "/home/b24me1066/eternal_ws/install/setup.bash" ]; then
    echo "Sourcing eternal_ws workspace..."
    source /home/b24me1066/eternal_ws/install/setup.bash
else
    echo "WARNING: Workspace not built. Run 'colcon build' first."
fi

# Set ROS2 Environment Variables
export ROS_DOMAIN_ID=42  # Change this if you have multiple ROS2 systems
export RMW_IMPLEMENTATION=rmw_cyclonedds_cpp  # Better performance than default FastDDS

# Gazebo Configuration for ROS2
export GAZEBO_MODEL_PATH=$GAZEBO_MODEL_PATH:$(ros2 pkg prefix scuttle_gazebo_ros2 2>/dev/null)/share/scuttle_gazebo_ros2/models
export GAZEBO_RESOURCE_PATH=$GAZEBO_RESOURCE_PATH:/usr/share/gazebo-11

# Source Gazebo setup for shader resources
if [ -f "/usr/share/gazebo/setup.sh" ]; then
    source /usr/share/gazebo/setup.sh
fi

# Verify setup
echo "═══════════════════════════════════════════"
echo "ROS2 Environment Configuration:"
echo "═══════════════════════════════════════════"
echo "ROS_VERSION:          $ROS_VERSION"
echo "ROS_DISTRO:           $ROS_DISTRO"
echo "ROS_DOMAIN_ID:        $ROS_DOMAIN_ID"
echo "RMW_IMPLEMENTATION:   $RMW_IMPLEMENTATION"
echo "═══════════════════════════════════════════"
echo "Gazebo Paths:"
echo "MODEL_PATH includes:  $(ros2 pkg prefix scuttle_gazebo_ros2 2>/dev/null)/share/scuttle_gazebo_ros2/models"
echo "═══════════════════════════════════════════"
echo ""
echo "Environment ready! You can now:"
echo "  - Launch Gazebo: ros2 launch scuttle_gazebo_ros2 warehouse_launch.py"
echo "  - Launch Nav2:   ros2 launch scuttle_navigation2 navigation_launch.py"
echo ""
