#!/bin/bash
# ROS1/ROS2 Bridge Environment Setup

# ROS1 Configuration (connecting through SSH tunnel)
export ROS_MASTER_URI=http://localhost:11311
unset ROS_HOSTNAME
unset ROS_IP

# ROS2 Configuration
export ROS_DOMAIN_ID=0

# Source ROS2 Humble (required)
source /opt/ros/humble/setup.bash

# Source ros1_bridge workspace
source ~/ros1_bridge/install/setup.bash

echo "✓ ROS1/ROS2 Bridge Environment Ready"
echo "  ROS_MASTER_URI: $ROS_MASTER_URI"
echo "  ROS_DOMAIN_ID: $ROS_DOMAIN_ID"
