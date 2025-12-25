#!/bin/bash
# Start bridge for navigation with Jetson

source ~/ros1_bridge/setup_bridge_env.sh

echo "Starting ROS1/ROS2 Bridge for Navigation..."
echo "This will bridge all topics from Jetson automatically"
echo ""

~/ros1_bridge/install/ros1_bridge/lib/ros1_bridge/dynamic_bridge
