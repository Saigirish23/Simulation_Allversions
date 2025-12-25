#!/bin/bash
# Dynamic Bridge - Auto-discovers and bridges all compatible topics

echo "Starting Dynamic Bridge (auto-discovery mode)..."
echo "This will bridge all compatible ROS1 ↔ ROS2 topics automatically"
echo ""

# Source environment
source ~/ros1_bridge_ws/setup_bridge_env.sh

echo ""
echo "Checking ROS1 Master connection (port 11311)..."
if timeout 2 bash -c "echo > /dev/tcp/localhost/11311" 2>/dev/null; then
    echo "✓ Connected to ROS1 Master"
else
    echo "✗ Cannot connect to ROS1 Master (port 11311)"
    echo "  Make sure reverse SSH tunnel is running from Jetson"
    exit 1
fi

echo ""
echo "Starting dynamic_bridge..."
echo "Press Ctrl+C to stop"
echo ""

ros2 run ros1_bridge dynamic_bridge
