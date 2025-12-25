#!/bin/bash
source ~/ros1_bridge/setup_bridge_env.sh

echo "Checking bridged topics..."
echo ""

for topic in /scan /odom /tf /tf_static /cmd_vel; do
    if ros2 topic list | grep -q "^${topic}$"; then
        echo "✓ ${topic} is bridged"
        ros2 topic hz ${topic} --once 2>&1 | head -1
    else
        echo "✗ ${topic} NOT bridged"
    fi
done
