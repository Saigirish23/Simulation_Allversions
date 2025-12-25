#!/bin/bash
# Quick Reference: Common Commands for ROS1/ROS2 Bridge Operation

cat << 'EOF'
╔══════════════════════════════════════════════════════════════════════╗
║          ROS1/ROS2 BRIDGE - QUICK REFERENCE CARD                     ║
╚══════════════════════════════════════════════════════════════════════╝

📋 INITIAL SETUP (One-time)
────────────────────────────────────────────────────────────────────────
1. Configure IPs:          Edit JETSON_IP in all ~/​*​.sh files
2. Setup SSH:              ssh-copy-id user@JETSON_IP
3. Configure network:      bash ~/network_config.sh
4. Build bridge:           bash ~/bridge_setup.sh (10-15 min)
5. Verify:                 bash ~/verify_bridge.sh

🚀 DAILY LAUNCH SEQUENCE
────────────────────────────────────────────────────────────────────────
Option A - Automated:
  bash ~/full_system_launch.sh

Option B - Manual (3 terminals):
  Terminal 1:  bash ~/jetson_control.sh       # Launch hardware
  Terminal 2:  bash ~/launch_bridge.sh        # Start bridge
  Terminal 3:  ros2 launch scuttle_navigation2 navigation_launch.py use_sim_time:=false

🔍 VERIFICATION COMMANDS
────────────────────────────────────────────────────────────────────────
Check ROS1 on Jetson:
  export ROS_MASTER_URI=http://JETSON_IP:11311
  rostopic list
  rostopic hz /scan

Check ROS2 bridged topics:
  ros2 topic list | grep -E "scan|odom|cmd_vel"
  ros2 topic echo /scan --once

Check bridge node:
  ros2 node list | grep bridge

Full system check:
  bash ~/verify_bridge.sh

🎮 ROBOT CONTROL
────────────────────────────────────────────────────────────────────────
Manual teleop:
  ros2 run teleop_twist_keyboard teleop_twist_keyboard

Send navigation goal:
  ros2 topic pub --once /goal_pose geometry_msgs/msg/PoseStamped \
    '{header: {frame_id: "map"}, pose: {position: {x: 2.0}}}'

Stop robot:
  ros2 topic pub --once /cmd_vel geometry_msgs/msg/Twist \
    '{linear: {x: 0.0}, angular: {z: 0.0}}'

📊 MONITORING
────────────────────────────────────────────────────────────────────────
Topic rates:
  ros2 topic hz /scan        # Should be ~10-15 Hz
  ros2 topic hz /odom        # Should be ~20-50 Hz

Topic bandwidth:
  ros2 topic bw /scan

Bridge CPU usage:
  top -p $(pgrep dynamic_bridge)

Jetson logs (remote):
  ssh user@JETSON_IP 'tail -f /tmp/*.log'

Network latency:
  ping JETSON_IP             # Should be <50ms

🔧 TROUBLESHOOTING
────────────────────────────────────────────────────────────────────────
Bridge can't connect to ROS1 master:
  1. Check: telnet JETSON_IP 11311
  2. Verify: ssh user@JETSON_IP 'rosnode list'
  3. Use tunnel: bash ~/ssh_tunnel.sh

Topics not bridging:
  1. Restart bridge: killall dynamic_bridge && bash ~/launch_bridge.sh
  2. Check types: ros2 run ros1_bridge dynamic_bridge --print-pairs
  3. View bridge output: ros2 run ros1_bridge dynamic_bridge -v

High latency:
  1. Check: ping -c 100 JETSON_IP
  2. Reduce scan rate on Jetson
  3. Use SSH tunnel for stability

Nav2 can't see obstacles:
  1. ros2 topic echo /scan --once (verify data)
  2. Check TF: ros2 run tf2_ros tf2_echo base_link laser
  3. Verify: grep "use_sim_time" ~/eternal_ws/src/scuttle_navigation2/config/*.yaml

⚠️ COMMON ERRORS & FIXES
────────────────────────────────────────────────────────────────────────
Error: "Cannot reach ROS1 master"
  Fix: bash ~/network_config.sh → configure firewall

Error: "No topics bridged"
  Fix: cd ~/ros1_bridge_ws && colcon build --packages-select ros1_bridge --cmake-force-configure

Error: "TF extrapolation error"
  Fix: Verify use_sim_time:=false in Nav2 launch

Error: "Bridge crashes"
  Fix: Use parameter_bridge instead of dynamic_bridge (see README)

🛑 SHUTDOWN SEQUENCE
────────────────────────────────────────────────────────────────────────
1. Stop Nav2:     Ctrl+C in Nav2 terminal
2. Stop bridge:   Ctrl+C in bridge terminal
3. Stop Jetson:   ssh user@JETSON_IP 'killall roslaunch roscore'

Or kill all:
  pkill -9 -f "ros2 launch"
  killall dynamic_bridge
  ssh user@JETSON_IP 'killall -9 roslaunch roscore rosmaster'

🔄 RESTART COMPONENTS
────────────────────────────────────────────────────────────────────────
Restart bridge only:
  killall dynamic_bridge
  bash ~/launch_bridge.sh

Restart Nav2 only:
  pkill -9 -f nav2
  ros2 launch scuttle_navigation2 navigation_launch.py use_sim_time:=false

Restart Jetson hardware:
  bash ~/jetson_control.sh

Full system restart:
  bash ~/full_system_launch.sh

📁 KEY FILES
────────────────────────────────────────────────────────────────────────
~/bridge_setup.sh              - Build ros1_bridge
~/launch_bridge.sh             - Start bridge
~/jetson_control.sh            - Remote Jetson launch
~/full_system_launch.sh        - Full system launch
~/verify_bridge.sh             - System verification
~/network_config.sh            - Network setup
~/BRIDGE_SETUP_README.md       - Complete documentation

~/ros1_bridge_ws/              - Bridge workspace
~/eternal_ws/                  - ROS2 simulation workspace

🌐 NETWORK CONFIGURATION
────────────────────────────────────────────────────────────────────────
GCP VM environment:
  export ROS_MASTER_URI=http://JETSON_IP:11311
  export ROS_DOMAIN_ID=0
  export ROS_LOCALHOST_ONLY=0
  source ~/ros1_bridge_ws/install/setup.bash

Jetson environment:
  export ROS_IP=JETSON_IP
  export ROS_MASTER_URI=http://JETSON_IP:11311
  source /opt/ros/noetic/setup.bash
  source ~/ws3/devel/setup.bash

Required ports:
  11311 (TCP)      - ROS1 Master
  33333-34000 (TCP) - ROS1 nodes
  7400-7500 (UDP)   - DDS discovery
  22 (TCP)          - SSH

🎯 TESTING CHECKLIST
────────────────────────────────────────────────────────────────────────
□ SSH to Jetson works
□ Can ping Jetson (<50ms)
□ Port 11311 reachable: telnet JETSON_IP 11311
□ Bridge prints pairs: ros2 run ros1_bridge dynamic_bridge --print-pairs
□ ROS1 topics visible: rostopic list (with ROS_MASTER_URI set)
□ Bridge node running: ros2 node list | grep bridge
□ /scan topic bridged: ros2 topic list | grep scan
□ Can read scan: ros2 topic echo /scan --once
□ Can send cmd_vel: ros2 topic pub /cmd_vel ...
□ Nav2 launches: no errors
□ RViz2 shows robot + scan

📚 DOCUMENTATION
────────────────────────────────────────────────────────────────────────
Full guide:   cat ~/BRIDGE_SETUP_README.md
Quick help:   bash ~/quick_reference.sh
Verify setup: bash ~/verify_bridge.sh

Online resources:
  ros1_bridge: https://github.com/ros2/ros1_bridge
  Nav2:        https://navigation.ros.org/

╔══════════════════════════════════════════════════════════════════════╗
║  Need help? Run: bash ~/verify_bridge.sh for detailed diagnostics   ║
╚══════════════════════════════════════════════════════════════════════╝
EOF
