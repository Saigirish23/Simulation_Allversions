#!/bin/bash
# Static Bridge - Forces bridging of specific topics (/scan, /odom, /tf)

echo "Starting Static Bridge (manual topic mapping)..."
echo "This forces bridging of: /scan, /odom, /tf, /tf_static"
echo ""

# Source environment
source ~/ros1_bridge_ws/setup_bridge_env.sh

echo ""
echo "Checking ROS1 Master connection..."
timeout 3 rostopic list > /dev/null 2>&1
if [ $? -eq 0 ]; then
    echo "✓ Connected to ROS1 Master"
else
    echo "✗ Cannot connect to ROS1 Master"
    exit 1
fi

echo "Starting parameter_bridge with static mappings..."
echo "Press Ctrl+C to stop"
echo ""

ros2 run ros1_bridge parameter_bridge \
  /scan@sensor_msgs/LaserScan@sensor_msgs/msg/LaserScan \
  /odom@nav_msgs/Odometry@nav_msgs/msg/Odometry \
  /tf@tf2_msgs/TFMessage@tf2_msgs/msg/TFMessage \
  /tf_static@tf2_msgs/TFMessage@tf2_msgs/msg/TFMessage
