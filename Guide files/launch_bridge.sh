#!/bin/bash
# Launch ros1_bridge to connect GCP VM (ROS2 Humble) ↔ Jetson Nano (ROS1 Noetic)

set -e

echo "=========================================="
echo "Starting ROS1 Bridge"
echo "=========================================="

# Source bridge environment
source ~/ros1_bridge_ws/setup_bridge_env.sh

# Verify Jetson ROS1 master is reachable
echo ""
echo "Checking connection to Jetson ROS1 master at $ROS_MASTER_URI..."
if ! timeout 5 bash -c "echo > /dev/tcp/${JETSON_IP}/11311" 2>/dev/null; then
    echo "ERROR: Cannot reach Jetson ROS1 master at ${JETSON_IP}:11311"
    echo ""
    echo "Troubleshooting:"
    echo "1. Check Jetson is powered on and running roscore"
    echo "2. Verify network connectivity: ping $JETSON_IP"
    echo "3. Check firewall allows port 11311"
    echo "4. Try SSH tunnel: ssh -L 11311:localhost:11311 ${JETSON_USER}@${JETSON_IP}"
    exit 1
fi
echo "✓ Jetson ROS1 master is reachable"

# Check ROS2 DDS discovery
echo ""
echo "ROS2 Configuration:"
echo "  ROS_DOMAIN_ID: $ROS_DOMAIN_ID"
echo "  ROS_LOCALHOST_ONLY: $ROS_LOCALHOST_ONLY"

# Display bridgeable message types
echo ""
echo "Available message type mappings:"
ros2 run ros1_bridge dynamic_bridge --print-pairs | grep -E "sensor_msgs|geometry_msgs|nav_msgs" | head -20

echo ""
echo "=========================================="
echo "Launching Dynamic Bridge"
echo "=========================================="
echo ""
echo "Bridging topics between:"
echo "  ROS1 (Jetson): $ROS_MASTER_URI"
echo "  ROS2 (Local):  Domain ID $ROS_DOMAIN_ID"
echo ""
echo "Press Ctrl+C to stop bridge"
echo ""

# Launch dynamic bridge with all topics
ros2 run ros1_bridge dynamic_bridge --bridge-all-topics
