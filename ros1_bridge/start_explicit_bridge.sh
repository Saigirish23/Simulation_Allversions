#!/bin/bash
source ~/ros1_bridge/setup_bridge_env.sh

echo "Starting explicit topic bridges for navigation..."

~/ros1_bridge/install/ros1_bridge/lib/ros1_bridge/parameter_bridge \
  /scan@sensor_msgs/LaserScan \
  /odom@nav_msgs/Odometry \
  /tf@tf2_msgs/TFMessage \
  /cmd_vel@geometry_msgs/Twist
