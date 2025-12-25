#!/bin/bash
echo "=== Testing SCUTTLE Mesh Paths ==="
echo ""

# Check if meshes exist
echo "1. Checking mesh files exist..."
MESH_DIR="$HOME/eternal_ws/install/scuttle_description_ros2/share/scuttle_description_ros2/meshes"
if [ -d "$MESH_DIR" ]; then
    echo "✓ Mesh directory found: $MESH_DIR"
    echo "  Files: $(ls -1 $MESH_DIR/*.stl 2>/dev/null | wc -l) STL files"
else
    echo "✗ Mesh directory NOT found!"
fi
echo ""

# Check Gazebo model path
echo "2. Checking GAZEBO_MODEL_PATH..."
echo "$GAZEBO_MODEL_PATH" | tr ':' '\n' | while read path; do
    if [ -n "$path" ]; then
        echo "  - $path"
    fi
done
echo ""

# Test package:// URI resolution
echo "3. Testing package:// URI resolution..."
TEST_MESH="package://scuttle_description_ros2/meshes/chassis_link.stl"
echo "  Testing: $TEST_MESH"

# Check if ROS can resolve it
if [ -f "$MESH_DIR/chassis_link.stl" ]; then
    echo "  ✓ File exists at resolved path"
else
    echo "  ✗ File NOT found at resolved path"
fi
echo ""

# Check URDF mesh references
echo "4. Checking URDF mesh references..."
URDF_FILE="$HOME/eternal_ws/src/scuttle_description_ros2/urdf/scuttle.xacro"
xacro "$URDF_FILE" 2>/dev/null | grep -c "package://scuttle_description_ros2/meshes" || echo "0"
echo "  Found $(xacro "$URDF_FILE" 2>/dev/null | grep -c 'package://scuttle_description_ros2/meshes') mesh references"
echo ""

echo "=== Recommendation ==="
echo "If meshes aren't visible in Gazebo, the issue is likely:"
echo "1. Gazebo can't resolve package:// URIs (needs gazebo_ros_paths_plugin)"
echo "2. STL files need to be converted to DAE/Collada for better Gazebo support"
echo "3. GAZEBO_MODEL_PATH doesn't include the install path"
