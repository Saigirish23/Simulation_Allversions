#!/bin/bash
# Dynamic Bridge - Auto-discovers and bridges all compatible topics

echo "Starting Dynamic Bridge (auto-discovery mode)..."
echo ""

# Source environment
source ~/ros1_bridge/setup_bridge_env.sh

echo ""
echo "Checking ROS1 Master connection..."
if timeout 2 bash -c "echo > /dev/tcp/localhost/11311" 2>/dev/null; then
    echo "✓ Connected to ROS1 Master at port 11311"
else
    echo "✗ Cannot connect to ROS1 Master"
    echo "  Ensure reverse SSH tunnel is running from Jetson"
    exit 1
fi

echo ""
echo "Starting dynamic_bridge..."
echo "Press Ctrl+C to stop"
echo ""

~/ros1_bridge/install/ros1_bridge/lib/ros1_bridge/dynamic_bridge
