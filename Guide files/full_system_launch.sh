#!/bin/bash
# Master Launch Script: Full System Integration
# Jetson Nano (ROS1 Hardware) ↔ GCP VM (ROS2 Nav2 Simulation)

set -e

JETSON_IP="<REPLACE_WITH_JETSON_IP>"
JETSON_USER="<REPLACE_WITH_JETSON_USERNAME>"

echo "========================================================================"
echo "SCUTTLE Full System Launch - Hybrid ROS1/ROS2 Architecture"
echo "========================================================================"
echo ""
echo "Architecture:"
echo "  Hardware Layer:  Jetson Nano (Ubuntu 20.04 + ROS Noetic)"
echo "                   ├─ LiDAR: /scan"
echo "                   ├─ Odometry: /odom"
echo "                   ├─ Base Control: /cmd_vel"
echo "                   └─ TF Tree: /tf"
echo ""
echo "  Bridge Layer:    GCP VM ros1_bridge"
echo "                   └─ Bidirectional topic translation"
echo ""
echo "  Navigation:      GCP VM (Ubuntu 22.04 + ROS2 Humble)"
echo "                   ├─ Nav2 Stack"
echo "                   ├─ SLAM Toolbox"
echo "                   └─ RViz2 Visualization"
echo ""
echo "========================================================================"
echo ""

# Check prerequisites
echo "Checking prerequisites..."

if [ ! -d ~/ros1_bridge_ws ]; then
    echo "ERROR: Bridge workspace not found. Run ~/bridge_setup.sh first"
    exit 1
fi

if [ ! -f ~/.ssh/id_rsa.pub ] && [ ! -f ~/.ssh/id_ed25519.pub ]; then
    echo "WARNING: No SSH key found. Setup key-based auth:"
    echo "  ssh-keygen -t ed25519"
    echo "  ssh-copy-id ${JETSON_USER}@${JETSON_IP}"
fi

# Update configuration files with actual IPs
echo ""
echo "Updating configuration files..."
sed -i "s/<REPLACE_WITH_JETSON_IP>/${JETSON_IP}/g" ~/ros1_bridge_ws/setup_bridge_env.sh
sed -i "s/<REPLACE_WITH_JETSON_USER>/${JETSON_USER}/g" ~/ros1_bridge_ws/setup_bridge_env.sh
sed -i "s/<REPLACE_WITH_JETSON_IP>/${JETSON_IP}/g" ~/jetson_control.sh
sed -i "s/<REPLACE_WITH_JETSON_USERNAME>/${JETSON_USER}/g" ~/jetson_control.sh

echo "✓ Configuration updated"

# Phase 1: Launch Jetson hardware
echo ""
echo "========================================================================"
echo "PHASE 1: Launching Jetson Hardware Nodes"
echo "========================================================================"
bash ~/jetson_control.sh

if [ $? -ne 0 ]; then
    echo "ERROR: Jetson hardware launch failed"
    exit 1
fi

# Wait for hardware to stabilize
echo ""
echo "Waiting for hardware to stabilize..."
sleep 5

# Phase 2: Launch ros1_bridge
echo ""
echo "========================================================================"
echo "PHASE 2: Starting ROS1 Bridge"
echo "========================================================================"
echo ""
echo "Opening bridge in new terminal..."
echo "Run in separate terminal: ~/launch_bridge.sh"
echo ""
read -p "Press Enter when bridge is running and showing active topics..."

# Verify bridge is working
echo ""
echo "Verifying bridge operation..."
source ~/ros1_bridge_ws/setup_bridge_env.sh

echo ""
echo "ROS2 topics (should include bridged ROS1 topics):"
timeout 5 ros2 topic list || echo "Waiting for topics..."

echo ""
echo "Checking for critical bridged topics:"
for topic in /scan /odom /cmd_vel; do
    if timeout 2 ros2 topic info $topic &>/dev/null; then
        echo "  ✓ $topic is bridged to ROS2"
    else
        echo "  ✗ $topic not found in ROS2"
    fi
done

# Phase 3: Launch Nav2 on GCP VM
echo ""
echo "========================================================================"
echo "PHASE 3: Launching Nav2 Stack (Real Hardware Mode)"
echo "========================================================================"

# Check if nav2 params need modification
NAV2_PARAMS=~/eternal_ws/src/scuttle_navigation2/config/nav2_params.yaml

if grep -q "use_sim_time: true" $NAV2_PARAMS; then
    echo ""
    echo "WARNING: Nav2 configured for simulation mode"
    echo "Updating to real hardware mode..."
    
    # Backup original
    cp $NAV2_PARAMS ${NAV2_PARAMS}.sim_backup
    
    # Switch to real hardware time
    sed -i 's/use_sim_time: true/use_sim_time: false/g' $NAV2_PARAMS
    
    echo "✓ Nav2 configured for real hardware (use_sim_time: false)"
    echo "  Backup saved: ${NAV2_PARAMS}.sim_backup"
fi

echo ""
echo "Launching Nav2..."
cd ~/eternal_ws
source install/setup.bash

# Launch Nav2 in background
ros2 launch scuttle_navigation2 navigation_launch.py use_sim_time:=false &
NAV2_PID=$!

sleep 10

# Phase 4: Launch RViz2 for visualization
echo ""
echo "========================================================================"
echo "PHASE 4: Starting RViz2 Visualization"
echo "========================================================================"

echo ""
echo "Opening RViz2 in new terminal..."
echo "Run in separate terminal:"
echo "  source ~/eternal_ws/install/setup.bash"
echo "  ros2 run rviz2 rviz2"
echo ""

# Phase 5: System health check
echo ""
echo "========================================================================"
echo "PHASE 5: System Health Check"
echo "========================================================================"

echo ""
echo "Active ROS2 nodes:"
ros2 node list

echo ""
echo "Active ROS2 topics:"
ros2 topic list | grep -E "scan|odom|cmd_vel|map|amcl|plan"

echo ""
echo "Bridge status:"
ros2 node list | grep bridge && echo "✓ Bridge node active" || echo "✗ Bridge not found"

echo ""
echo "Nav2 status:"
ros2 node list | grep -E "controller|planner|recoveries" && echo "✓ Nav2 nodes active" || echo "✗ Nav2 not fully loaded"

echo ""
echo "========================================================================"
echo "System Launch Complete!"
echo "========================================================================"
echo ""
echo "System Status:"
echo "  • Jetson Hardware: Running at ${JETSON_IP}"
echo "  • ROS1 Bridge:     $(ros2 node list | grep bridge || echo 'Check terminal')"
echo "  • Nav2 Stack:      PID $NAV2_PID"
echo ""
echo "Testing Commands:"
echo "  # View LiDAR data"
echo "  ros2 topic echo /scan"
echo ""
echo "  # Send navigation goal (example: 2m forward)"
echo "  ros2 topic pub --once /goal_pose geometry_msgs/msg/PoseStamped \\"
echo "    '{header: {frame_id: map}, pose: {position: {x: 2.0, y: 0.0, z: 0.0}}}'"
echo ""
echo "  # Manual control"
echo "  ros2 run teleop_twist_keyboard teleop_twist_keyboard"
echo ""
echo "Monitoring:"
echo "  # Watch Jetson logs"
echo "  ssh ${JETSON_USER}@${JETSON_IP} 'tail -f /tmp/*.log'"
echo ""
echo "  # Monitor bridge performance"
echo "  ros2 topic hz /scan"
echo "  ros2 topic bw /scan"
echo ""
echo "Shutdown:"
echo "  1. Ctrl+C Nav2 (PID: $NAV2_PID)"
echo "  2. Ctrl+C Bridge terminal"
echo "  3. ssh ${JETSON_USER}@${JETSON_IP} 'killall roslaunch roscore'"
echo ""
echo "========================================================================"
