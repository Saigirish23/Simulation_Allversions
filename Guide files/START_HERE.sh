
#!/bin/bash
# First Steps Guide - Run this to get started

cat << 'EOF'

╔══════════════════════════════════════════════════════════════════════════╗
║                                                                          ║
║                   🎯 FIRST STEPS GUIDE 🎯                                ║
║                                                                          ║
║            ROS1/ROS2 Bridge Setup for Jetson Nano Integration           ║
║                                                                          ║
╚══════════════════════════════════════════════════════════════════════════╝


📋 WHAT YOU HAVE:

  Hardware Robot (Jetson Nano):
    • Ubuntu 20.04 + ROS Noetic
    • LiDAR sensor (ldlidar_sl_ros or rplidar_ros)
    • Robot base controller (Nox_robot)
    • SLAM (slam_gmapping)
    • Workspace: ~/ws3

  Simulation VM (Current machine - GCP):
    • Ubuntu 22.04 + ROS2 Humble
    • Nav2 navigation stack
    • SLAM Toolbox
    • Gazebo simulation
    • Workspace: ~/eternal_ws

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

🎯 YOUR GOAL:

  Connect the real robot hardware to the simulation environment so:
    1. Real sensors (LiDAR) → Nav2 on simulation VM
    2. Nav2 commands → Real robot motors
    3. No need to install ROS2 on Jetson
    4. No need to upgrade Jetson OS

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

✅ STEP-BY-STEP SETUP (30 minutes total):

┌──────────────────────────────────────────────────────────────────────┐
│ STEP 1: Find Your Jetson's IP Address (2 minutes)                   │
└──────────────────────────────────────────────────────────────────────┘

  On your Jetson Nano, run:
    hostname -I
  
  Or from this machine, if you know Jetson's hostname:
    ping jetson-nano.local
  
  Write down the IP: ___.___.___.___


┌──────────────────────────────────────────────────────────────────────┐
│ STEP 2: Update All Configuration Files (1 minute)                   │
└──────────────────────────────────────────────────────────────────────┘

  Run the interactive configuration tool:
    bash ~/update_jetson_ip.sh
  
  This will ask for:
    • Jetson IP address (from Step 1)
    • Jetson username (e.g., "jetson" or "nvidia")
  
  It automatically updates all 9 configuration files.


┌──────────────────────────────────────────────────────────────────────┐
│ STEP 3: Setup SSH Key Authentication (3 minutes)                    │
└──────────────────────────────────────────────────────────────────────┘

  Generate SSH key (if you don't have one):
    ssh-keygen -t ed25519 -C "gcp-to-jetson"
    (Press Enter 3 times to accept defaults)
  
  Copy key to Jetson:
    ssh-copy-id your_username@JETSON_IP
    (Enter Jetson password when prompted)
  
  Test connection:
    ssh your_username@JETSON_IP "echo 'SSH works!'"
    (Should print "SSH works!" without asking for password)


┌──────────────────────────────────────────────────────────────────────┐
│ STEP 4: Configure Network & Firewall (5 minutes)                    │
└──────────────────────────────────────────────────────────────────────┘

  Run the network configuration script:
    bash ~/network_config.sh
  
  This will:
    • Configure GCP VM firewall (ports 11311, 33333-34000, 7400-7500)
    • Configure Jetson firewall (via SSH)
    • Test connectivity
    • Create SSH tunnel alternative
  
  Follow the prompts and answer 'y' when asked to configure firewalls.


┌──────────────────────────────────────────────────────────────────────┐
│ STEP 5: Build ros1_bridge (15 minutes - automated)                  │
└──────────────────────────────────────────────────────────────────────┘

  Build the bridge from source:
    bash ~/bridge_setup.sh
  
  This will:
    • Clone ros1_bridge source code
    • Clone minimal ROS1 message packages
    • Build everything with colcon
    • Create environment setup script
  
  ⏱️  Takes 10-15 minutes - Go get coffee! ☕
  
  When done, you'll see: "Bridge Setup Complete!"


┌──────────────────────────────────────────────────────────────────────┐
│ STEP 6: Verify Setup (5 minutes)                                    │
└──────────────────────────────────────────────────────────────────────┘

  Run comprehensive diagnostics:
    bash ~/verify_bridge.sh
  
  This checks:
    ✓ SSH connection to Jetson

    
    ✓ ROS1 Master reachability
    ✓ Bridge build status
    ✓ Network connectivity
    ✓ Firewall configuration
  
  All tests should show ✓ (green checkmarks).


┌──────────────────────────────────────────────────────────────────────┐
│ STEP 7: Launch Full System (2 minutes)                              │
└──────────────────────────────────────────────────────────────────────┘

  Automated launch (recommended):
    bash ~/full_system_launch.sh
  
  OR manual launch (3 terminals):
  
    Terminal 1 - Jetson Hardware:
      bash ~/jetson_control.sh
    
    Terminal 2 - Bridge:
      bash ~/launch_bridge.sh
    
    Terminal 3 - Nav2:
      source ~/eternal_ws/install/setup.bash
      ros2 launch scuttle_navigation2 navigation_launch.py use_sim_time:=false

  When successful, you'll see:
    • Jetson hardware nodes active
    • Bridge node bridging topics
    • Nav2 stack running
    • Topics like /scan, /odom, /cmd_vel visible in ROS2

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

🧪 TESTING YOUR SETUP:

  After launch, test these commands:

  1. Check bridged topics:
     ros2 topic list | grep -E "scan|odom|cmd_vel"
     (Should show all three topics)

  2. View LiDAR data:
     ros2 topic echo /scan --once
     (Should show laser scan ranges)

  3. Control robot manually:
     ros2 run teleop_twist_keyboard teleop_twist_keyboard
     (Use i, j, l, , keys - robot should move!)

  4. Send navigation goal:
     ros2 topic pub --once /goal_pose geometry_msgs/msg/PoseStamped \
       '{header: {frame_id: "map"}, pose: {position: {x: 1.0}}}'
     (Robot should navigate to 1m forward)

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

❓ TROUBLESHOOTING:

  Problem: "Cannot reach Jetson ROS1 master"
    → Check: ping JETSON_IP
    → Check: telnet JETSON_IP 11311
    → Try: bash ~/ssh_tunnel.sh (creates SSH tunnel)

  Problem: "Topics not bridging"
    → Restart bridge: killall dynamic_bridge && bash ~/launch_bridge.sh
    → Check Jetson topics: ssh user@JETSON_IP "rostopic list"

  Problem: "High latency"
    → Check: ping -c 100 JETSON_IP (should be <50ms)
    → Reduce lidar rate on Jetson

  Problem: "Bridge crashes"
    → Rebuild: cd ~/ros1_bridge_ws && rm -rf build install
                bash ~/bridge_setup.sh

  Full diagnostics: bash ~/verify_bridge.sh

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

📚 DOCUMENTATION:

  Complete guide:    less ~/BRIDGE_SETUP_README.md
  Quick reference:   bash ~/quick_reference.sh
  Verify system:     bash ~/verify_bridge.sh
  
  Online resources:
    • ros1_bridge: https://github.com/ros2/ros1_bridge
    • Nav2:        https://navigation.ros.org/

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

🎯 QUICK CHECKLIST:

  Setup Phase:
    ☐ Found Jetson IP address
    ☐ Ran update_jetson_ip.sh
    ☐ Setup SSH keys
    ☐ Ran network_config.sh
    ☐ Built bridge (bridge_setup.sh)
    ☐ Verified setup (verify_bridge.sh)

  Launch Phase:
    ☐ Started Jetson hardware
    ☐ Started bridge
    ☐ Launched Nav2
    ☐ Opened RViz2

  Testing Phase:
    ☐ Saw /scan topic in ROS2
    ☐ Controlled robot with teleop
    ☐ Sent navigation goal
    ☐ Robot responded to commands

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

🚀 READY TO START?

  Begin with Step 1:
    bash ~/update_jetson_ip.sh

  Or read full documentation:
    less ~/BRIDGE_SETUP_README.md

  Need help?
    bash ~/quick_reference.sh

╔══════════════════════════════════════════════════════════════════════════╗
║  Good luck! Your hybrid ROS1/ROS2 system will be running in 30 minutes! ║
╚══════════════════════════════════════════════════════════════════════════╝

EOF
