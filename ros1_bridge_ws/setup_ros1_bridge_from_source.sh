#!/bin/bash
set -e

# =============================================================================
# CONFIGURATION - EDIT THESE VARIABLES BEFORE RUNNING
# =============================================================================

# Remote Jetson Nano details (edit these!)
JETSON_IP="172.31.8.149"          # Change to your Jetson's IP address
JETSON_USER="bcca"                 # Change to your Jetson username (used only in messages)

# ROS versions
ROS1_DISTRO="noetic"
ROS2_DISTRO="humble"

# Workspace directories
ROS1_WS="$HOME/ros1_noetic_ws"
ROS1_INSTALL="$ROS1_WS/install_isolated"
BRIDGE_WS="$HOME/ros1_bridge_ws"
ROS2_WS="$HOME/eternal_ws"

# ROS 2 installation (assumed installed from debs)
ROS2_INSTALL="/opt/ros/$ROS2_DISTRO"

# ROS 1 repositories (minimal-ish set for ros1_bridge)
ROS1_REPOS=(
    "https://github.com/ros/catkin.git"
    "https://github.com/ros/ros_comm.git"
    "https://github.com/ros/roscpp_core.git"
    "https://github.com/ros/rosconsole.git"
    "https://github.com/ros/ros.git"
    "https://github.com/ros/ros_comm_msgs.git"
    "https://github.com/ros/common_msgs.git"
    "https://github.com/ros/geometry2.git"
    "https://github.com/ros/geometry.git"
    "https://github.com/ros/actionlib.git"
)

# ros1_bridge version (compatible with Humble)
ROS1_BRIDGE_TAG="0.10.3"

# =============================================================================
# HELPER FUNCTIONS
# =============================================================================

print_header() {
    echo ""
    echo "======================================================================"
    echo "$1"
    echo "======================================================================"
    echo ""
}

check_dependency() {
    if ! command -v "$1" &> /dev/null; then
        echo "Error: $1 is not installed. Please install it first."
        exit 1
    fi
}

# =============================================================================
# PREREQUISITE CHECKS
# =============================================================================

print_header "Checking prerequisites"

# Check Ubuntu version
if ! grep -q "22.04" /etc/os-release; then
    echo "Warning: This script is designed for Ubuntu 22.04 (Jammy)"
fi

# Check ROS 2 installation
if [ ! -d "$ROS2_INSTALL" ]; then
    echo "Error: ROS 2 $ROS2_DISTRO not found at $ROS2_INSTALL"
    echo "Please install ROS 2 $ROS2_DISTRO first:"
    echo "https://docs.ros.org/en/$ROS2_DISTRO/Installation/Ubuntu-Install-Debians.html"
    exit 1
fi

# Check necessary tools
check_dependency git
check_dependency wget
check_dependency python3

# =============================================================================
# INSTALL SYSTEM DEPENDENCIES
# =============================================================================

print_header "Installing system dependencies"

sudo apt-get update
sudo apt-get install -y \
    build-essential \
    python3-dev \
    python3-pip \
    cmake \
    libboost-all-dev \
    liblog4cxx-dev \
    python3-rosdep \
    python3-vcstool \
    libtinyxml2-dev \
    liblz4-dev \
    python3-osrf-pycommon \
    python3-catkin-pkg \
    python3-catkin-tools

pip3 install --user catkin-pkg rospkg

# =============================================================================
# SETUP ROS 1 WORKSPACE
# =============================================================================

print_header "Setting up ROS 1 Noetic workspace"

# Create workspace directories
mkdir -p "$ROS1_WS/src"
cd "$ROS1_WS"

# Initialize ROSDEP if needed
if [ ! -f "/etc/ros/rosdep/sources.list.d/20-default.list" ]; then
    sudo rosdep init || true  # Ignore if already initialized
fi
rosdep update || true  # On Jammy some debian.yaml warnings are normal

# Clone ROS 1 core repositories
cd "$ROS1_WS/src"
for repo in "${ROS1_REPOS[@]}"; do
    repo_name=$(basename "$repo" .git)
    if [ -d "$repo_name" ]; then
        echo "Repository $repo_name already exists, skipping clone..."
    else
        echo "Cloning $repo_name..."
        # Try ROS1_DISTRO-devel; if that fails, fall back to default branch
        if ! git clone -b "${ROS1_DISTRO}-devel" "$repo"; then
            echo "Branch ${ROS1_DISTRO}-devel not found for $repo_name, cloning default branch..."
            git clone "$repo"
        fi
    fi
done

# Clone additional required packages for Noetic on Ubuntu 22.04
if [ ! -d "rosconsole_bridge" ]; then
    git clone -b "${ROS1_DISTRO}-devel" https://github.com/ros/rosconsole_bridge.git || \
    git clone https://github.com/ros/rosconsole_bridge.git
fi

if [ ! -d "pluginlib" ]; then
    git clone -b "${ROS1_DISTRO}-devel" https://github.com/ros/pluginlib.git || \
    git clone https://github.com/ros/pluginlib.git
fi

if [ ! -d "class_loader" ]; then
    git clone -b "${ROS1_DISTRO}-devel" https://github.com/ros/class_loader.git || \
    git clone https://github.com/ros/class_loader.git
fi

# Install ROS 1 dependencies
print_header "Installing ROS 1 dependencies with rosdep"
cd "$ROS1_WS"

set +e
rosdep install --from-paths src --ignore-src -r -y --rosdistro "$ROS1_DISTRO"
ROSDEP_STATUS=$?
set -e

echo ""
echo "rosdep exit status: $ROSDEP_STATUS"
echo "Note: Some 'Cannot locate rosdep definition' warnings are normal"
echo "for Ubuntu 22.04 when building ROS 1 Noetic from source."
echo ""

# =============================================================================
# BUILD ROS 1 FROM SOURCE
# =============================================================================

print_header "Building ROS 1 Noetic from source"

cd "$ROS1_WS"

# catkin_make_isolated from source tree
CATKIN_MAKE_ISOLATED="./src/catkin/bin/catkin_make_isolated"

if [ ! -x "$CATKIN_MAKE_ISOLATED" ]; then
    echo "catkin_make_isolated script not found at $CATKIN_MAKE_ISOLATED"
    echo "Check that the 'catkin' repo was cloned correctly into $ROS1_WS/src"
    exit 1
fi

if [ ! -f "$ROS1_INSTALL/setup.bash" ]; then
    print_header "Building full ROS 1 workspace (this will take a while)..."
    "$CATKIN_MAKE_ISOLATED" --install -DCMAKE_BUILD_TYPE=Release
    echo "ROS 1 build completed successfully!"
else
    echo "ROS 1 already built at $ROS1_INSTALL"
    echo "Skipping build..."
fi

# =============================================================================
# SETUP ROS 1 BRIDGE WORKSPACE
# =============================================================================

print_header "Setting up ros1_bridge workspace"

# Create bridge workspace
mkdir -p "$BRIDGE_WS/src"
cd "$BRIDGE_WS"

# Clone ros1_bridge
if [ ! -d "$BRIDGE_WS/src/ros1_bridge" ]; then
    cd "$BRIDGE_WS/src"
    git clone https://github.com/ros2/ros1_bridge.git
    cd ros1_bridge
    git checkout "$ROS1_BRIDGE_TAG"
else
    echo "ros1_bridge already cloned, updating..."
    cd "$BRIDGE_WS/src/ros1_bridge"
    git fetch --all
    git checkout "$ROS1_BRIDGE_TAG"
fi

# =============================================================================
# BUILD ROS 1 BRIDGE
# =============================================================================

print_header "Building ros1_bridge"

cd "$BRIDGE_WS"

# Source all environments before building
source "$ROS1_INSTALL/setup.bash"
source "$ROS2_INSTALL/setup.bash"
if [ -f "$ROS2_WS/install/setup.bash" ]; then
    source "$ROS2_WS/install/setup.bash"
fi

# Build with colcon
colcon build \
    --packages-select ros1_bridge \
    --cmake-force-configure \
    --cmake-args \
        -DCMAKE_BUILD_TYPE=Release \
        -DROS1_INSTALL_DIR="$ROS1_INSTALL" \
        --no-warn-unused-cli

# =============================================================================
# CREATE ENVIRONMENT SETUP SCRIPT
# =============================================================================

print_header "Creating bridge environment setup script"

ENV_SCRIPT="$BRIDGE_WS/setup_bridge_env.sh"
cat > "$ENV_SCRIPT" << EOF
#!/bin/bash
# =============================================================================
# ROS 1 Bridge Environment Setup
# Generated by setup script on $(date)
# =============================================================================

# Network configuration for remote ROS 1 master on Jetson Nano
export ROS_MASTER_URI=http://${JETSON_IP}:11311

# Get local IP for ROS communication
LOCAL_IP=\$(ip -o -4 addr list | grep -v '127.0.0.1' | awk '{print \$4}' | cut -d/ -f1 | head -n1)
if [ -n "\$LOCAL_IP" ]; then
    export ROS_IP=\$LOCAL_IP
    export ROS_HOSTNAME=\$LOCAL_IP
else
    echo "Warning: Could not determine local IP address"
    export ROS_IP=127.0.0.1
    export ROS_HOSTNAME=localhost
fi

# ROS 2 network configuration (defaults)
export ROS_DOMAIN_ID=0
export ROS_LOCALHOST_ONLY=0

# Source ROS 1 (built from source)
source "$ROS1_INSTALL/setup.bash"

# Source ROS 2 (installed from debs)
source "$ROS2_INSTALL/setup.bash"

# Source local ROS 2 workspace (if it exists)
if [ -f "$ROS2_WS/install/setup.bash" ]; then
    source "$ROS2_WS/install/setup.bash"
fi

# Source ros1_bridge workspace
source "$BRIDGE_WS/install/setup.bash"

echo "======================================================================"
echo "ROS 1 Bridge Environment Loaded"
echo "======================================================================"
echo "ROS_MASTER_URI: \$ROS_MASTER_URI"
echo "ROS_IP: \$ROS_IP"
echo "ROS_DOMAIN_ID: \$ROS_DOMAIN_ID"
echo ""
echo "To test the bridge:"
echo "  1. Ensure ROS 1 is running on Jetson at \$ROS_MASTER_URI"
echo "  2. Run: ros2 run ros1_bridge dynamic_bridge --print-pairs"
echo "  3. Or run: ros2 run ros1_bridge dynamic_bridge"
echo "======================================================================"
EOF

chmod +x "$ENV_SCRIPT"

# =============================================================================
# CREATE TEST SCRIPT
# =============================================================================

print_header "Creating test script"

TEST_SCRIPT="$BRIDGE_WS/test_bridge.sh"
cat > "$TEST_SCRIPT" << EOF
#!/bin/bash
# Test script for ros1_bridge

source "$ENV_SCRIPT"

echo ""
echo "Testing ROS 1 connectivity to Jetson..."
if timeout 2 rostopic list > /dev/null 2>&1; then
    echo "✓ Successfully connected to ROS 1 master at \$ROS_MASTER_URI"
else
    echo "✗ Cannot connect to ROS 1 master at \$ROS_MASTER_URI"
    echo "  Please check:"
    echo "  1. Jetson is powered on and connected to network"
    echo "  2. IP address is correct: ${JETSON_IP}"
    echo "  3. ROS 1 is running on Jetson (run 'roscore')"
    echo "  4. Network firewall allows port 11311"
    exit 1
fi

echo ""
echo "Testing ROS 2..."
if ros2 topic list > /dev/null 2>&1; then
    echo "✓ ROS 2 is working correctly"
else
    echo "✗ ROS 2 is not working"
    exit 1
fi

echo ""
echo "Testing ros1_bridge..."
echo "Available bridge pairs:"
ros2 run ros1_bridge dynamic_bridge --print-pairs

echo ""
echo "Test completed!"
echo "To run the bridge continuously: ros2 run ros1_bridge dynamic_bridge"
EOF

chmod +x "$TEST_SCRIPT"

# =============================================================================
# SUMMARY
# =============================================================================

print_header "Setup Complete!"

echo "✅ ROS 1 Noetic built from source at: $ROS1_INSTALL"
echo "✅ ros1_bridge built at: $BRIDGE_WS/install"
echo ""
echo "📝 IMPORTANT CONFIGURATION:"
echo "   Edit the JETSON_IP in this script or in: $ENV_SCRIPT"
echo "   Current JETSON_IP is set to: $JETSON_IP"
echo ""
echo "🚀 USAGE INSTRUCTIONS:"
echo "   1. Ensure Jetson Nano is running ROS 1 (roscore) at \$ROS_MASTER_URI"
echo "   2. On this machine, source the bridge environment:"
echo "      source $ENV_SCRIPT"
echo "   3. Test the connection:"
echo "      $TEST_SCRIPT"
echo "   4. Run the dynamic bridge:"
echo "      ros2 run ros1_bridge dynamic_bridge"
echo ""
echo "🔧 TROUBLESHOOTING:"
echo "   - If bridge compilation failed, ensure all ROS 1 packages built correctly"
echo "   - Check network connectivity: ping $JETSON_IP"
echo "   - Verify ROS_MASTER_URI is accessible: curl \$ROS_MASTER_URI"
echo "   - For build issues, check logs in: $BRIDGE_WS/log"
echo ""

# =============================================================================
# FINAL CHECKS
# =============================================================================

print_header "Final verification"

# Verify ROS 1 installation
if [ -f "$ROS1_INSTALL/lib/libroscpp.so" ] || ls "$ROS1_INSTALL/lib" | grep -q "libroscpp"; then
    echo "✓ ROS 1 roscpp library found"
else
    echo "✗ ROS 1 roscpp library NOT found - bridge may not work"
fi

# Verify bridge was built
if ls "$BRIDGE_WS/install/lib" | grep -q "ros1_bridge"; then
    echo "✓ ros1_bridge library/executables built successfully"
else
    echo "✗ ros1_bridge artifacts NOT found - check build logs in $BRIDGE_WS/log"
fi

echo ""
echo "Setup script completed!"
echo "Next step: Edit JETSON_IP if needed, then run:"
echo "  source $ENV_SCRIPT"
echo "and then:"
echo "  ros2 run ros1_bridge dynamic_bridge"

