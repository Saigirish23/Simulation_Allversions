#!/bin/bash
# ROS1/ROS2 Bridge Environment Setup
# Works without ROS1 Noetic installed (uses compiled bridge)

# JETSON CONFIGURATION
export JETSON_IP="172.31.8.149"
export JETSON_PUBLIC_IP="34.131.86.12"
export JETSON_USER="ubuntu"

# ROS1 Configuration (for connecting to Jetson's ROS1 master)
export ROS_MASTER_URI=http://localhost:11311
export ROS_IP=127.0.0.1
export ROS_HOSTNAME=localhost

# ROS2 Configuration
export ROS_DOMAIN_ID=0

# Source ROS2 Humble (required)
source /opt/ros/humble/setup.bash

# Source ros1_bridge workspace (has ROS1 libs compiled in)
source ~/ros1_bridge_ws/install/setup.bash

echo "✓ ROS1/ROS2 Bridge Environment Ready"
echo "  ROS_MASTER_URI: $ROS_MASTER_URI"
echo "  ROS_DOMAIN_ID: $ROS_DOMAIN_ID"
