#!/bin/bash
# ros1_bridge Source Build for Ubuntu 22.04 → Jetson Nano ROS1 Connection
# This builds ONLY the bridge without full ROS Noetic installation

set -e

echo "=========================================="
echo "ROS1 Bridge Setup for Remote ROS1 Master"
echo "=========================================="

# Configuration
JETSON_IP="<REPLACE_WITH_JETSON_IP>"  # e.g., 192.168.1.100
BRIDGE_WS=~/ros1_bridge_ws

echo "Step 1: Install minimal ROS1 communication libraries (no full Noetic)"
echo "-----------------------------------------------------------------------"

# Install only the minimal ROS1 client libraries needed for network communication
sudo apt update
sudo apt install -y \
    build-essential \
    cmake \
    git \
    python3-rosdep \
    python3-colcon-common-extensions \
    python3-vcstool \
    wget

# Install minimal ROS1 Python packages (pure Python, no binary conflicts)
sudo apt install -y \
    python3-rospkg \
    python3-catkin-pkg

# Install ROS1 message generation tools (source-buildable)
sudo apt install -y \
    libboost-all-dev \
    libtinyxml2-dev \
    liblz4-dev \
    libbz2-dev

echo ""
echo "Step 2: Create bridge workspace and clone source repositories"
echo "--------------------------------------------------------------"

mkdir -p $BRIDGE_WS/src
cd $BRIDGE_WS/src

# Clone ros1_bridge (Humble branch)
git clone https://github.com/ros2/ros1_bridge.git -b humble

# Clone minimal ROS1 message packages (we'll build these from source)
mkdir -p ros1_msgs
cd ros1_msgs

# Clone core ROS1 communication packages
git clone https://github.com/ros/common_msgs.git -b noetic-devel
git clone https://github.com/ros/std_msgs.git -b kinetic-devel
git clone https://github.com/ros/geometry_msgs.git -b kinetic-devel
git clone https://github.com/ros-perception/vision_opencv.git -b noetic

# Clone ROS1 core message infrastructure
cd $BRIDGE_WS/src
git clone https://github.com/ros/ros_comm_msgs.git -b kinetic-devel
git clone https://github.com/ros/roscpp_core.git -b kinetic-devel

echo ""
echo "Step 3: Source ROS2 Humble environment"
echo "---------------------------------------"
source /opt/ros/humble/setup.bash
source ~/eternal_ws/install/setup.bash

echo ""
echo "Step 4: Install ROS1 bridge dependencies"
echo "-----------------------------------------"
cd $BRIDGE_WS
rosdep update
rosdep install --from-paths src --ignore-src -r -y || true

echo ""
echo "Step 5: Build the bridge workspace"
echo "-----------------------------------"
cd $BRIDGE_WS

# Build with specific arguments to handle cross-ROS communication
colcon build \
    --symlink-install \
    --cmake-args \
        -DCMAKE_BUILD_TYPE=Release \
        -DBUILD_TESTING=OFF

echo ""
echo "Step 6: Create environment setup script"
echo "----------------------------------------"

cat > $BRIDGE_WS/setup_bridge_env.sh << 'EOF'
#!/bin/bash
# Bridge Environment Configuration

# Jetson Nano ROS1 Master Configuration
export JETSON_IP="<REPLACE_WITH_JETSON_IP>"
export JETSON_USER="<REPLACE_WITH_JETSON_USERNAME>"

# ROS1 Network Configuration (connects to remote Jetson master)
export ROS_MASTER_URI=http://${JETSON_IP}:11311
export ROS_IP=$(hostname -I | awk '{print $1}')
export ROS_HOSTNAME=$(hostname)

# ROS2 Configuration
export ROS_DOMAIN_ID=0
export ROS_LOCALHOST_ONLY=0

# Source ROS2 Humble
source /opt/ros/humble/setup.bash
source ~/eternal_ws/install/setup.bash

# Source Bridge Workspace
source ~/ros1_bridge_ws/install/setup.bash

echo "Bridge environment configured:"
echo "  ROS_MASTER_URI: $ROS_MASTER_URI"
echo "  ROS_IP: $ROS_IP"
echo "  ROS_DOMAIN_ID: $ROS_DOMAIN_ID"
EOF

chmod +x $BRIDGE_WS/setup_bridge_env.sh

# Update the placeholder in the generated file
sed -i "s/<REPLACE_WITH_JETSON_IP>/$JETSON_IP/g" $BRIDGE_WS/setup_bridge_env.sh

echo ""
echo "=========================================="
echo "Bridge Setup Complete!"
echo "=========================================="
echo ""
echo "Next steps:"
echo "1. Edit ~/ros1_bridge_ws/setup_bridge_env.sh and set:"
echo "   - JETSON_IP (currently: $JETSON_IP)"
echo "   - JETSON_USER"
echo ""
echo "2. Test bridge connection:"
echo "   source ~/ros1_bridge_ws/setup_bridge_env.sh"
echo "   ros2 run ros1_bridge dynamic_bridge --print-pairs"
echo ""
echo "3. Launch full system with ~/full_system_launch.sh"
