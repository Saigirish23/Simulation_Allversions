#!/bin/bash
# Clean Gazebo launch for ROS2 Foxy - kills existing processes and sets up environment

echo "Cleaning up any existing Gazebo processes..."
killall -9 gzserver gzclient 2>/dev/null
sleep 1

# Start with completely clean environment - no bashrc
exec env -i HOME=$HOME TERM=$TERM DISPLAY=$DISPLAY USER=$USER PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin bash --noprofile --norc << 'EOFSCRIPT'

# Source only ROS 2 Foxy
source /opt/ros/foxy/setup.bash

# Source eternal_ws
source /home/b24me1066/eternal_ws/install/setup.bash

# Source Gazebo resources to fix shader/resource errors
if [ -f "/usr/share/gazebo/setup.sh" ]; then
    source /usr/share/gazebo/setup.sh
fi

# Set ROS2 environment
export ROS_DOMAIN_ID=42
export RMW_IMPLEMENTATION=rmw_cyclonedds_cpp

echo "Environment ready - launching Gazebo..."
ros2 launch scuttle_gazebo_ros2 warehouse_launch.py

EOFSCRIPT
