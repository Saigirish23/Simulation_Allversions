#!/bin/bash
# Clean Nav2 launcher to avoid ROS1/ROS2 library conflicts

# Source ROS2 Foxy
source /opt/ros/foxy/setup.bash
cd /home/b24me1066/eternal_ws
source install/setup.bash

# Filter out Noetic paths from environment
export LD_LIBRARY_PATH=$(echo $LD_LIBRARY_PATH | tr ':' '\n' | grep -v noetic | tr '\n' ':' | sed 's/:$//')
export PYTHONPATH=$(echo $PYTHONPATH | tr ':' '\n' | grep -v noetic | tr '\n' ':' | sed 's/:$//')
export PATH=$(echo $PATH | tr ':' '\n' | grep -v noetic | tr '\n' ':' | sed 's/:$//')
export CMAKE_PREFIX_PATH=$(echo $CMAKE_PREFIX_PATH | tr ':' '\n' | grep -v noetic | tr '\n' ':' | sed 's/:$//')

# Unset ROS1 variables
unset ROS_ROOT
unset ROS_PACKAGE_PATH
unset ROS_MASTER_URI
unset ROS_PYTHON_VERSION

# Launch Nav2
ros2 launch test_nav2.py
