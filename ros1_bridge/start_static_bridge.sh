#!/bin/bash
# Static Bridge - Forces bridging of specific topics

echo "Starting Static Bridge..."

# Source environment
source ~/ros1_bridge/setup_bridge_env.sh

echo "Starting parameter_bridge for navigation topics..."
echo "Bridging: /scan, /odom, /tf, /tf_static"
echo ""

# Correct syntax: topic_name:ros1_type:ros2_type
~/ros1_bridge/install/ros1_bridge/lib/ros1_bridge/parameter_bridge \
  /scan:sensor_msgs/LaserScan:sensor_msgs/msg/LaserScan \
  /odom:nav_msgs/Odometry:nav_msgs/msg/Odometry \
  /tf:tf2_msgs/TFMessage:tf2_msgs/msg/TFMessage \
  /tf_static:tf2_msgs/TFMessage:tf2_msgs/msg/TFMessage
