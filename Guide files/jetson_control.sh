#!/bin/bash
# Remote control script for Jetson Nano hardware launch
# Run from GCP VM to start all hardware nodes on Jetson

set -e

# Configuration
JETSON_IP="<REPLACE_WITH_JETSON_IP>"
JETSON_USER="<REPLACE_WITH_JETSON_USERNAME>"
JETSON_WS="/home/${JETSON_USER}/ws3"

echo "=========================================="
echo "Jetson Nano Hardware Launch"
echo "=========================================="
echo "Target: ${JETSON_USER}@${JETSON_IP}"
echo "Workspace: ${JETSON_WS}"
echo ""

# Function to SSH and run command
run_on_jetson() {
    ssh -o ConnectTimeout=5 ${JETSON_USER}@${JETSON_IP} "$1"
}

# Check connection
echo "Step 1: Checking SSH connection to Jetson..."
if ! run_on_jetson "echo 'Connected'" &>/dev/null; then
    echo "ERROR: Cannot SSH to Jetson at ${JETSON_USER}@${JETSON_IP}"
    echo ""
    echo "Setup SSH key-based authentication:"
    echo "  ssh-copy-id ${JETSON_USER}@${JETSON_IP}"
    exit 1
fi
echo "✓ SSH connection successful"

# Kill existing roscore/nodes
echo ""
echo "Step 2: Cleaning up existing ROS1 processes..."
run_on_jetson "killall -9 roscore rosmaster roslaunch rosout 2>/dev/null || true"
sleep 2

# Start roscore
echo ""
echo "Step 3: Starting roscore on Jetson..."
run_on_jetson "source /opt/ros/noetic/setup.bash && \
    export ROS_IP=${JETSON_IP} && \
    export ROS_MASTER_URI=http://${JETSON_IP}:11311 && \
    nohup roscore > /tmp/roscore.log 2>&1 &"
sleep 3

# Verify roscore is running
if ! run_on_jetson "curl -s http://localhost:11311 > /dev/null"; then
    echo "ERROR: roscore failed to start. Check /tmp/roscore.log on Jetson"
    exit 1
fi
echo "✓ roscore running"

# Launch LiDAR (ldlidar or rplidar - uncomment the one you use)
echo ""
echo "Step 4: Launching LiDAR..."

# Option A: LD-06 LiDAR
run_on_jetson "source /opt/ros/noetic/setup.bash && \
    source ${JETSON_WS}/devel/setup.bash && \
    export ROS_IP=${JETSON_IP} && \
    export ROS_MASTER_URI=http://${JETSON_IP}:11311 && \
    nohup roslaunch ldlidar_sl_ros ld06.launch > /tmp/lidar.log 2>&1 &" || \
# Option B: RPLiDAR A1 (fallback)
run_on_jetson "source /opt/ros/noetic/setup.bash && \
    source ${JETSON_WS}/devel/setup.bash && \
    export ROS_IP=${JETSON_IP} && \
    export ROS_MASTER_URI=http://${JETSON_IP}:11311 && \
    nohup roslaunch rplidar_ros rplidar.launch > /tmp/lidar.log 2>&1 &"

sleep 3
echo "✓ LiDAR launched"

# Launch robot base (Nox_robot)
echo ""
echo "Step 5: Launching robot base controller..."
run_on_jetson "source /opt/ros/noetic/setup.bash && \
    source ${JETSON_WS}/devel/setup.bash && \
    export ROS_IP=${JETSON_IP} && \
    export ROS_MASTER_URI=http://${JETSON_IP}:11311 && \
    nohup roslaunch nox_robot nox_bringup.launch > /tmp/robot_base.log 2>&1 &" || \
echo "WARNING: Nox_robot launch may need manual configuration"

sleep 3
echo "✓ Robot base launched"

# Optional: Launch SLAM on Jetson (or run on GCP VM instead)
echo ""
echo "Step 6: Launching SLAM (gmapping)..."
read -p "Run SLAM on Jetson? (y/n, recommended: n - run on GCP instead): " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    run_on_jetson "source /opt/ros/noetic/setup.bash && \
        source ${JETSON_WS}/devel/setup.bash && \
        export ROS_IP=${JETSON_IP} && \
        export ROS_MASTER_URI=http://${JETSON_IP}:11311 && \
        nohup roslaunch slam_gmapping slam_gmapping.launch > /tmp/slam.log 2>&1 &"
    sleep 3
    echo "✓ SLAM launched on Jetson"
else
    echo "⊙ SLAM skipped (will run on GCP VM)"
fi

# Verify topics are publishing
echo ""
echo "Step 7: Verifying hardware topics..."
sleep 2

echo ""
echo "Active ROS1 topics on Jetson:"
run_on_jetson "source /opt/ros/noetic/setup.bash && \
    export ROS_MASTER_URI=http://${JETSON_IP}:11311 && \
    rostopic list"

echo ""
echo "Checking critical topics:"
for topic in /scan /odom /cmd_vel /tf; do
    if run_on_jetson "source /opt/ros/noetic/setup.bash && \
        export ROS_MASTER_URI=http://${JETSON_IP}:11311 && \
        timeout 2 rostopic echo $topic -n 1 > /dev/null 2>&1"; then
        echo "  ✓ $topic is publishing"
    else
        echo "  ✗ $topic not detected"
    fi
done

echo ""
echo "=========================================="
echo "Jetson Hardware Launch Complete!"
echo "=========================================="
echo ""
echo "Monitor logs on Jetson:"
echo "  ssh ${JETSON_USER}@${JETSON_IP}"
echo "  tail -f /tmp/roscore.log"
echo "  tail -f /tmp/lidar.log"
echo "  tail -f /tmp/robot_base.log"
echo ""
echo "View topics from GCP VM:"
echo "  export ROS_MASTER_URI=http://${JETSON_IP}:11311"
echo "  rostopic list"
echo ""
echo "Next: Run ~/launch_bridge.sh to start ros1_bridge"
