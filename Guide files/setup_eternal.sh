#!/bin/bash
# Quick setup script for eternal_ws

cd ~/eternal_ws
source /opt/ros/foxy/setup.bash
source install/setup.bash
export RMW_IMPLEMENTATION=rmw_cyclonedds_cpp
export ROS_DOMAIN_ID=0

echo "========================================="
echo "eternal_ws ROS2 Workspace Ready!"
echo "========================================="
echo ""
echo "Available launch commands:"
echo ""
echo "1. Gazebo Warehouse:"
echo "   ros2 launch scuttle_gazebo_ros2 warehouse_launch.py"
echo ""
echo "2. SLAM:"
echo "   ros2 launch scuttle_navigation2 online_async_launch.py"
echo ""
echo "3. Localization:"
echo "   ros2 launch scuttle_navigation2 localization_launch.py"
echo ""
echo "4. Navigation:"
echo "   ros2 launch scuttle_navigation2 navigation_launch.py"
echo ""
echo "5. Waypoint Navigator:"
echo "   python3 src/scuttle_navigation2/launch/waypoint_navigator.py"
echo ""
echo "========================================="
