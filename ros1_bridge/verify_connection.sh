#!/bin/bash
# Verify Bridge Connection

echo "════════════════════════════════════════════════════════════"
echo "ROS1/ROS2 Bridge Verification"
echo "════════════════════════════════════════════════════════════"

source ~/ros1_bridge/setup_bridge_env.sh

echo ""
echo "Test 1: Loopback Alias"
if ip addr show lo | grep -q "172.31.8.149"; then
    echo "✓ Loopback alias configured (172.31.8.149)"
else
    echo "✗ Loopback alias missing"
    echo "  Run: sudo ip addr add 172.31.8.149/32 dev lo"
    exit 1
fi

echo ""
echo "Test 2: ROS1 Master (port 11311)"
if timeout 2 bash -c "echo > /dev/tcp/localhost/11311" 2>/dev/null; then
    echo "✓ Port 11311 is open (ROS1 Master reachable)"
else
    echo "✗ Port 11311 not reachable"
    echo "  Check reverse SSH tunnel from Jetson"
    exit 1
fi

echo ""
echo "Test 3: Bridge Executables"
if [ -x ~/ros1_bridge/install/ros1_bridge/lib/ros1_bridge/dynamic_bridge ]; then
    echo "✓ dynamic_bridge found"
else
    echo "✗ dynamic_bridge not found"
    exit 1
fi

echo ""
echo "════════════════════════════════════════════════════════════"
echo "✓ All checks passed - ready to start bridge"
echo "════════════════════════════════════════════════════════════"
echo ""
echo "Start bridge:"
echo "  ~/ros1_bridge/start_dynamic_bridge.sh"
echo "  ~/ros1_bridge/start_static_bridge.sh"
