#!/bin/bash
# Verification and Troubleshooting Commands for ROS1/ROS2 Bridge

echo "========================================================================"
echo "ROS1/ROS2 Bridge Verification Suite"
echo "========================================================================"
echo ""

JETSON_IP="<REPLACE_WITH_JETSON_IP>"
JETSON_USER="<REPLACE_WITH_JETSON_USERNAME>"

# Source environment
source ~/ros1_bridge_ws/setup_bridge_env.sh

echo "Test 1: Jetson ROS1 Master Connectivity"
echo "=========================================="
echo "Checking ROS_MASTER_URI: $ROS_MASTER_URI"

if timeout 3 curl -s http://${JETSON_IP}:11311 > /dev/null; then
    echo "✓ ROS1 Master is reachable"
    
    # Use rosnode (if rosbash tools available)
    echo ""
    echo "ROS1 nodes on Jetson:"
    export ROS_MASTER_URI=http://${JETSON_IP}:11311
    timeout 5 rosnode list 2>/dev/null || echo "  (Install ros-noetic-rosbash for rosnode)"
    
    echo ""
    echo "ROS1 topics on Jetson:"
    timeout 5 rostopic list 2>/dev/null || \
        ssh ${JETSON_USER}@${JETSON_IP} "source /opt/ros/noetic/setup.bash && rostopic list"
else
    echo "✗ Cannot reach ROS1 Master"
    echo ""
    echo "Troubleshooting:"
    echo "  1. Check roscore on Jetson: ssh ${JETSON_USER}@${JETSON_IP} 'rosnode list'"
    echo "  2. Verify firewall: telnet ${JETSON_IP} 11311"
    echo "  3. Try SSH tunnel: ~/ssh_tunnel.sh"
    exit 1
fi

echo ""
echo "Test 2: ROS2 DDS Discovery"
echo "=========================================="
echo "ROS_DOMAIN_ID: $ROS_DOMAIN_ID"
echo ""

ros2 daemon stop
ros2 daemon start
sleep 2

echo "ROS2 nodes:"
ros2 node list

echo ""
echo "ROS2 topics:"
ros2 topic list

echo ""
echo "Test 3: Bridge Node Detection"
echo "=========================================="

if ros2 node list | grep -q bridge; then
    echo "✓ Bridge node is running"
    
    echo ""
    echo "Bridge node details:"
    ros2 node info $(ros2 node list | grep bridge | head -1)
else
    echo "✗ Bridge node not found"
    echo ""
    echo "Start bridge: ~/launch_bridge.sh"
    exit 1
fi

echo ""
echo "Test 4: Critical Topic Bridging"
echo "=========================================="

REQUIRED_TOPICS=("/scan" "/odom" "/cmd_vel" "/tf")

for topic in "${REQUIRED_TOPICS[@]}"; do
    echo ""
    echo "Checking: $topic"
    
    # Check ROS1 side
    if timeout 2 rostopic echo ${topic} -n 1 &>/dev/null || \
       ssh ${JETSON_USER}@${JETSON_IP} "source /opt/ros/noetic/setup.bash && source ~/ws3/devel/setup.bash && timeout 2 rostopic echo ${topic} -n 1" &>/dev/null; then
        echo "  ✓ Publishing on ROS1"
    else
        echo "  ✗ Not found on ROS1"
        continue
    fi
    
    # Check ROS2 side (bridged)
    if timeout 3 ros2 topic echo ${topic} --once &>/dev/null; then
        echo "  ✓ Bridged to ROS2"
        
        # Show topic info
        echo "  ROS2 topic info:"
        ros2 topic info ${topic} | grep -E "Type|Publisher|Subscription" | sed 's/^/    /'
        
        # Show message rate
        echo "  Message rate:"
        timeout 3 ros2 topic hz ${topic} 2>&1 | head -3 | sed 's/^/    /'
    else
        echo "  ✗ Not bridged to ROS2"
        echo "    Check bridge terminal for errors"
    fi
done

echo ""
echo "Test 5: Message Type Compatibility"
echo "=========================================="

echo "Checking bridgeable message types..."
ros2 run ros1_bridge dynamic_bridge --print-pairs 2>/dev/null | grep -E "sensor_msgs|geometry_msgs|nav_msgs" | head -20

echo ""
echo "Test 6: Bidirectional Communication"
echo "=========================================="

echo "Testing ROS2 → ROS1 (cmd_vel publishing)..."
echo "Publishing test velocity command..."

timeout 2 ros2 topic pub --once /cmd_vel geometry_msgs/msg/Twist \
    "{linear: {x: 0.0, y: 0.0, z: 0.0}, angular: {x: 0.0, y: 0.0, z: 0.0}}" &

sleep 1

if ssh ${JETSON_USER}@${JETSON_IP} \
    "source /opt/ros/noetic/setup.bash && timeout 2 rostopic echo /cmd_vel -n 1" &>/dev/null; then
    echo "✓ ROS2 → ROS1 bridging works (cmd_vel received on Jetson)"
else
    echo "✗ ROS2 → ROS1 bridging failed"
fi

echo ""
echo "Test 7: Network Latency"
echo "=========================================="

echo "Measuring latency to Jetson..."
ping -c 10 ${JETSON_IP} | tail -1

echo ""
echo "Recommended latency: <50ms for real-time control"

echo ""
echo "Test 8: TF Tree Validation"
echo "=========================================="

echo "Checking TF transforms (ROS2 side)..."
if timeout 5 ros2 run tf2_ros tf2_echo base_link laser 2>/dev/null; then
    echo "✓ TF tree is available"
else
    echo "⊙ TF tree check timed out (this is normal if frames don't exist yet)"
fi

echo ""
echo "Generating TF tree PDF..."
timeout 10 ros2 run tf2_tools view_frames 2>/dev/null && echo "✓ Generated: frames.pdf" || echo "⊙ Skipped"

echo ""
echo "Test 9: Bridge Performance Metrics"
echo "=========================================="

echo "Topic bandwidth (ROS2 side):"
for topic in /scan /odom; do
    if ros2 topic list | grep -q "^${topic}$"; then
        echo ""
        echo "$topic bandwidth:"
        timeout 3 ros2 topic bw ${topic} 2>&1 | head -3 | sed 's/^/  /'
    fi
done

echo ""
echo "Test 10: System Resource Usage"
echo "=========================================="

if pgrep -f "ros1_bridge" > /dev/null; then
    BRIDGE_PID=$(pgrep -f "ros1_bridge")
    echo "Bridge process: PID $BRIDGE_PID"
    echo ""
    ps -p $BRIDGE_PID -o %cpu,%mem,cmd | sed 's/^/  /'
else
    echo "Bridge process not found"
fi

echo ""
echo "========================================================================"
echo "Verification Complete!"
echo "========================================================================"
echo ""
echo "Summary:"
echo "  • ROS1 Master: $(curl -s http://${JETSON_IP}:11311 > /dev/null && echo '✓ Connected' || echo '✗ Unreachable')"
echo "  • ROS2 Daemon:  $(ros2 daemon status | grep -q running && echo '✓ Running' || echo '✗ Stopped')"
echo "  • Bridge Node:  $(ros2 node list | grep -q bridge && echo '✓ Active' || echo '✗ Not found')"
echo "  • /scan topic:  $(ros2 topic list | grep -q '^/scan$' && echo '✓ Bridged' || echo '✗ Missing')"
echo "  • /odom topic:  $(ros2 topic list | grep -q '^/odom$' && echo '✓ Bridged' || echo '✗ Missing')"
echo "  • /cmd_vel:     $(ros2 topic list | grep -q '^/cmd_vel$' && echo '✓ Bridged' || echo '✗ Missing')"
echo ""
echo "Troubleshooting Commands:"
echo "  # View bridge output"
echo "  ps aux | grep ros1_bridge"
echo ""
echo "  # Monitor topics"
echo "  watch -n 1 'ros2 topic list | wc -l'"
echo ""
echo "  # Check Jetson logs"
echo "  ssh ${JETSON_USER}@${JETSON_IP} 'tail -f /tmp/*.log'"
echo ""
echo "  # Restart bridge"
echo "  killall dynamic_bridge && ~/launch_bridge.sh"
echo ""
