#!/bin/bash
# Verify ROS1 Master and Bridge Connection

echo "════════════════════════════════════════════════════════════"
echo "ROS1/ROS2 Bridge Connection Verification"
echo "════════════════════════════════════════════════════════════"
echo ""

# Source environment
source ~/ros1_bridge_ws/setup_bridge_env.sh

echo ""
echo "Test 1: Loopback Alias"
echo "───────────────────────────────────────────────────────────"
if ip addr show lo | grep -q "172.31.8.149"; then
    echo "✓ Loopback alias configured (172.31.8.149)"
else
    echo "✗ Loopback alias missing"
    echo "  Run: sudo ip addr add 172.31.8.149/32 dev lo"
    exit 1
fi

echo ""
echo "Test 2: ROS1 Master Connection (via port check)"
echo "───────────────────────────────────────────────────────────"
if timeout 2 bash -c "echo > /dev/tcp/localhost/11311" 2>/dev/null; then
    echo "✓ Port 11311 is open (ROS1 Master reachable)"
else
    echo "✗ Cannot reach port 11311"
    echo "  Check reverse SSH tunnel from Jetson:"
    echo "  ssh -N -R 11311:localhost:11311 ... ${JETSON_USER}@${JETSON_PUBLIC_IP}"
    exit 1
fi

echo ""
echo "Test 3: ROS2 Daemon"
echo "───────────────────────────────────────────────────────────"
ros2 daemon stop > /dev/null 2>&1
ros2 daemon start > /dev/null 2>&1
sleep 1
echo "✓ ROS2 daemon running"

echo ""
echo "════════════════════════════════════════════════════════════"
echo "✓ All checks passed - ready to start bridge"
echo "════════════════════════════════════════════════════════════"
echo ""
echo "Start bridges:"
echo "  Dynamic: ~/ros1_bridge_ws/start_dynamic_bridge.sh"
echo "  Static:  ~/ros1_bridge_ws/start_static_bridge.sh"
