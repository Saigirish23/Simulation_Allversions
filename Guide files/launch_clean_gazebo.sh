#!/bin/bash

# Clean Gazebo launcher for ROS2 Foxy (no ROS1 contamination)

# Kill any existing gazebo
pkill -9 gzserver gzclient 2>/dev/null

# Start with absolutely clean environment
env -i \
  HOME=$HOME \
  USER=$USER \
  PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin \
  SHELL=/bin/bash \
  TERM=$TERM \
  DISPLAY=$DISPLAY \
  bash --noprofile --norc << 'INNER_EOF'

# Source ONLY ROS2 Foxy
source /opt/ros/foxy/setup.bash

# Source workspace
source /home/b24me1066/eternal_ws/install/setup.bash

# Remove any Noetic paths that leaked in
export LD_LIBRARY_PATH=$(echo $LD_LIBRARY_PATH | tr ':' '\n' | grep -v noetic | tr '\n' ':' | sed 's/:$//')
export PYTHONPATH=$(echo $PYTHONPATH | tr ':' '\n' | grep -v noetic | tr '\n' ':' | sed 's/:$//')
export PATH=$(echo $PATH | tr ':' '\n' | grep -v noetic | tr '\n' ':' | sed 's/:$//')
export CMAKE_PREFIX_PATH=$(echo $CMAKE_PREFIX_PATH | tr ':' '\n' | grep -v noetic | tr '\n' ':' | sed 's/:$//')
export PKG_CONFIG_PATH=$(echo $PKG_CONFIG_PATH | tr ':' '\n' | grep -v noetic | tr '\n' ':' | sed 's/:$//')

# Verify clean environment
echo "=== Environment Check ==="
echo "ROS_DISTRO: $ROS_DISTRO"
echo "Checking for Noetic contamination..."
if echo "$LD_LIBRARY_PATH" | grep -q noetic; then
    echo "WARNING: Noetic still in LD_LIBRARY_PATH"
else
    echo "✓ LD_LIBRARY_PATH clean"
fi

# Launch Gazebo
cd /home/b24me1066/eternal_ws
exec ros2 launch scuttle_gazebo_ros2 warehouse_launch.py

INNER_EOF
