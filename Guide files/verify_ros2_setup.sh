#!/bin/bash
# Quick test script to verify ROS2 setup is correct

echo "════════════════════════════════════════════════════"
echo "ROS2 Foxy Workspace Verification"
echo "════════════════════════════════════════════════════"

# Check ROS distro
if [ "$ROS_DISTRO" != "foxy" ]; then
    echo "❌ FAIL: ROS_DISTRO is '$ROS_DISTRO', expected 'foxy'"
    echo "   Run: source ~/eternal_ws/setup_ros2_environment.sh"
    exit 1
else
    echo "✓ ROS_DISTRO: foxy"
fi

# Check workspace sourced
if [ -z "$COLCON_PREFIX_PATH" ]; then
    echo "❌ FAIL: Workspace not sourced"
    echo "   Run: source ~/eternal_ws/setup_ros2_environment.sh"
    exit 1
else
    echo "✓ Workspace sourced"
fi

# Check packages
echo ""
echo "Checking packages..."
for pkg in scuttle_description_ros2 scuttle_gazebo_ros2 scuttle_navigation2 scuttle_bringup_ros2; do
    if ros2 pkg prefix $pkg &>/dev/null; then
        echo "✓ $pkg found"
    else
        echo "❌ $pkg NOT FOUND - rebuild needed"
    fi
done

# Check mesh files
echo ""
echo "Checking mesh files..."
MESH_DIR=$(ros2 pkg prefix scuttle_description_ros2 2>/dev/null)/share/scuttle_description_ros2/meshes
if [ -d "$MESH_DIR" ]; then
    MESH_COUNT=$(ls -1 "$MESH_DIR"/*.stl 2>/dev/null | wc -l)
    echo "✓ Mesh directory exists: $MESH_COUNT STL files found"
else
    echo "❌ Mesh directory not found"
fi

# Check Gazebo models
echo ""
echo "Checking Gazebo models..."
MODEL_DIR=$(ros2 pkg prefix scuttle_gazebo_ros2 2>/dev/null)/share/scuttle_gazebo_ros2/models
if [ -d "$MODEL_DIR" ]; then
    MODEL_COUNT=$(find "$MODEL_DIR" -mindepth 1 -maxdepth 1 -type d 2>/dev/null | wc -l)
    echo "✓ Model directory exists: $MODEL_COUNT models found"
else
    echo "❌ Model directory not found"
fi

# Check environment variables
echo ""
echo "Environment Variables:"
echo "  ROS_DOMAIN_ID:      ${ROS_DOMAIN_ID:-NOT SET}"
echo "  RMW_IMPLEMENTATION: ${RMW_IMPLEMENTATION:-NOT SET}"

echo ""
echo "════════════════════════════════════════════════════"
echo "Verification complete!"
echo "════════════════════════════════════════════════════"
echo ""
echo "To launch Gazebo:"
echo "  ros2 launch scuttle_gazebo_ros2 warehouse_launch.py"
echo ""
