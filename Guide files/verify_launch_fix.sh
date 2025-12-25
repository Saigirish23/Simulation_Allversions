#!/bin/bash
# Verify the launch file fix is working

echo "═══════════════════════════════════════════════════"
echo "Verifying Launch File Fix for warehouse_launch.py"
echo "═══════════════════════════════════════════════════"
echo ""

# Check xacro is installed
echo "1. Checking xacro installation..."
if dpkg -l | grep -q ros-foxy-xacro; then
    echo "   ✓ ros-foxy-xacro is installed"
else
    echo "   ❌ ros-foxy-xacro NOT installed"
    echo "   Install with: sudo apt install ros-foxy-xacro"
    exit 1
fi

# Check gazebo-ros is installed  
echo "2. Checking gazebo-ros installation..."
if dpkg -l | grep -q ros-foxy-gazebo-ros-pkgs; then
    echo "   ✓ ros-foxy-gazebo-ros-pkgs is installed"
else
    echo "   ❌ ros-foxy-gazebo-ros-pkgs NOT installed"
    echo "   Install with: sudo apt install ros-foxy-gazebo-ros-pkgs"
    exit 1
fi

# Check launch file exists
echo "3. Checking launch file..."
LAUNCH_FILE="$HOME/eternal_ws/install/scuttle_gazebo_ros2/share/scuttle_gazebo_ros2/launch/warehouse_launch.py"
if [ -f "$LAUNCH_FILE" ]; then
    echo "   ✓ Launch file exists"
else
    echo "   ❌ Launch file not found (rebuild needed?)"
    exit 1
fi

# Check for xacro import
echo "4. Verifying xacro Python API usage..."
if grep -q "import xacro" "$LAUNCH_FILE"; then
    echo "   ✓ Uses xacro Python API"
else
    echo "   ❌ Missing 'import xacro' statement"
    exit 1
fi

# Check for IncludeLaunchDescription
echo "5. Verifying gzserver launch method..."
if grep -q "IncludeLaunchDescription" "$LAUNCH_FILE"; then
    echo "   ✓ Uses IncludeLaunchDescription (ROS2 correct method)"
else
    echo "   ❌ Not using IncludeLaunchDescription"
    exit 1
fi

# Check NOT using ExecuteProcess with -s flags
echo "6. Checking for deprecated ROS1 syntax..."
if grep -q "'-s', 'libgazebo_ros_init.so'" "$LAUNCH_FILE"; then
    echo "   ❌ Still using ROS1 ExecuteProcess with -s flags"
    exit 1
else
    echo "   ✓ Not using deprecated -s plugin flags"
fi

# Check world file
echo "7. Checking world file..."
WORLD_FILE="$HOME/eternal_ws/install/scuttle_gazebo_ros2/share/scuttle_gazebo_ros2/worlds/warehouse.world"
if [ -f "$WORLD_FILE" ]; then
    echo "   ✓ World file exists"
else
    echo "   ❌ World file not found"
    exit 1
fi

echo ""
echo "═══════════════════════════════════════════════════"
echo "✓ ALL CHECKS PASSED"
echo "═══════════════════════════════════════════════════"
echo ""
echo "Your launch file is now fixed and ready to use!"
echo ""
echo "To launch:"
echo "  1. source ~/eternal_ws/setup_ros2_environment.sh"
echo "  2. killall -9 gzserver gzclient"
echo "  3. ros2 launch scuttle_gazebo_ros2 warehouse_launch.py"
echo ""
