#!/bin/bash
# Clean ROS2-only Gazebo launch
exec env -i \
  HOME="$HOME" \
  USER="$USER" \
  LOGNAME="$LOGNAME" \
  PATH="/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin" \
  SHELL="/bin/bash" \
  TERM="$TERM" \
  DISPLAY="$DISPLAY" \
  bash --noprofile --norc << 'INNEREOF'

# Source only ROS2
source /opt/ros/foxy/setup.bash
source /home/b24me1066/eternal_ws/install/setup.bash

# Remove ROS1 Noetic from PYTHONPATH
export PYTHONPATH=$(echo $PYTHONPATH | tr ':' '\n' | grep -v noetic | paste -sd:)
export LD_LIBRARY_PATH=$(echo $LD_LIBRARY_PATH | tr ':' '\n' | grep -v noetic | paste -sd:)
export PKG_CONFIG_PATH=$(echo $PKG_CONFIG_PATH | tr ':' '\n' | grep -v noetic | paste -sd:)
export CMAKE_PREFIX_PATH=$(echo $CMAKE_PREFIX_PATH | tr ':' '\n' | grep -v noetic | paste -sd:)

echo "=== Launching Gazebo Warehouse ===" 
echo "ROS_DISTRO: $ROS_DISTRO"
echo "ROS_VERSION: $ROS_VERSION"
echo ""

ros2 launch scuttle_gazebo_ros2 warehouse_launch.py

INNEREOF
