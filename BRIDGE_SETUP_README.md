# ROS1/ROS2 Bridge Setup Guide
## Hybrid Architecture: Jetson Nano (ROS1 Noetic) ↔ GCP VM (ROS2 Humble)

---

## System Architecture

```
┌─────────────────────────────────────────────────────────────────────┐
│                      JETSON NANO (Ubuntu 20.04)                      │
│                          ROS1 Noetic                                 │
├─────────────────────────────────────────────────────────────────────┤
│  Hardware Drivers:                                                   │
│  • ldlidar_sl_ros  → /scan (sensor_msgs/LaserScan)                 │
│  • Nox_robot       → /odom (nav_msgs/Odometry)                      │
│                    ← /cmd_vel (geometry_msgs/Twist)                 │
│  • slam_gmapping   → /map, /tf                                      │
└─────────────────────────────────────────────────────────────────────┘
                              ↕ (ROS_MASTER_URI)
┌─────────────────────────────────────────────────────────────────────┐
│                    GCP VM (Ubuntu 22.04)                             │
│                  ros1_bridge (Source Build)                          │
├─────────────────────────────────────────────────────────────────────┤
│  Bidirectional Topic Translation:                                   │
│  ROS1 /scan   → ROS2 /scan                                          │
│  ROS1 /odom   → ROS2 /odom                                          │
│  ROS1 /tf     → ROS2 /tf                                            │
│  ROS2 /cmd_vel → ROS1 /cmd_vel                                      │
└─────────────────────────────────────────────────────────────────────┘
                              ↕ (DDS/ROS2)
┌─────────────────────────────────────────────────────────────────────┐
│                    GCP VM (Ubuntu 22.04)                             │
│                     ROS2 Humble Stack                                │
├─────────────────────────────────────────────────────────────────────┤
│  Navigation:                                                         │
│  • Nav2 (AMCL, Controller, Planner)                                 │
│  • SLAM Toolbox (alternative to gmapping)                           │
│  • RViz2 (visualization)                                            │
│  • eternal_ws (SCUTTLE simulation workspace)                        │
└─────────────────────────────────────────────────────────────────────┘
```

---

## Prerequisites

### On Jetson Nano (DO NOT CHANGE)
- ✅ Ubuntu 20.04
- ✅ ROS Noetic installed
- ✅ Hardware packages in ~/ws3/src:
  - ldlidar_sl_ros
  - Nox_robot
  - rplidar_ros
  - slam_gmapping
- ✅ All hardware tested and working

### On GCP VM (Current Machine)
- ✅ Ubuntu 22.04
- ✅ ROS2 Humble desktop installed
- ✅ eternal_ws workspace built
- ❌ ROS Noetic NOT installed (prevents conflicts)

---

## Quick Start (5 Steps)

### Step 1: Configure Network Settings

Edit these files and replace placeholders:
```bash
# Replace in ALL scripts:
JETSON_IP="192.168.1.XXX"        # Your Jetson's actual IP
JETSON_USER="your_username"       # Your Jetson username

# Edit these files:
nano ~/bridge_setup.sh           # Line 9
nano ~/jetson_control.sh         # Line 7-8
nano ~/full_system_launch.sh     # Line 7-8
nano ~/network_config.sh         # Line 14
nano ~/verify_bridge.sh          # Line 7-8
```

**Find Jetson IP:**
```bash
# On Jetson:
hostname -I
```

### Step 2: Setup SSH Key Authentication

```bash
# Generate SSH key (if not exists)
ssh-keygen -t ed25519 -C "gcp-vm-to-jetson"

# Copy to Jetson
ssh-copy-id your_username@JETSON_IP

# Test
ssh your_username@JETSON_IP "echo 'SSH OK'"
```

### Step 3: Configure Network and Firewall

```bash
# Run network configuration
bash ~/network_config.sh

# Follow prompts to:
# - Configure GCP firewall
# - Set up local ufw rules
# - Configure Jetson firewall (via SSH)
```

### Step 4: Build ros1_bridge

```bash
# Build bridge workspace (takes ~10-15 minutes)
bash ~/bridge_setup.sh

# Verify build
source ~/ros1_bridge_ws/install/setup.bash
ros2 run ros1_bridge dynamic_bridge --print-pairs | grep LaserScan
# Should show: sensor_msgs/LaserScan mapping
```

### Step 5: Launch Full System

```bash
# Option A: Full automated launch
bash ~/full_system_launch.sh

# Option B: Manual step-by-step
# Terminal 1: Launch Jetson hardware
bash ~/jetson_control.sh

# Terminal 2: Start bridge
bash ~/launch_bridge.sh

# Terminal 3: Launch Nav2
cd ~/eternal_ws
source install/setup.bash
ros2 launch scuttle_navigation2 navigation_launch.py use_sim_time:=false

# Terminal 4: Open RViz2
ros2 run rviz2 rviz2
```

---

## Detailed Setup Instructions

### 1. Network Configuration

**Required Ports:**

| Port | Protocol | Purpose | Direction |
|------|----------|---------|-----------|
| 11311 | TCP | ROS1 Master | Jetson → GCP VM |
| 33333-34000 | TCP | ROS1 Nodes | Bidirectional |
| 7400-7500 | UDP | DDS Discovery | GCP VM local |
| 22 | TCP | SSH | GCP VM → Jetson |

**Firewall Configuration:**

**On GCP VM:**
```bash
# Allow incoming from Jetson
sudo ufw allow from JETSON_IP to any port 11311 proto tcp
sudo ufw allow from JETSON_IP to any port 33333:34000 proto tcp
sudo ufw allow 7400:7500/udp
sudo ufw reload
```

**On Jetson (via SSH):**
```bash
ssh user@JETSON_IP
sudo ufw allow 11311/tcp
sudo ufw allow 33333:34000/tcp
sudo ufw allow 7400:7500/udp
sudo ufw reload
```

**GCP Console Firewall Rule:**
```bash
# Via gcloud CLI:
gcloud compute firewall-rules create ros-bridge-ingress \
    --direction=INGRESS \
    --priority=1000 \
    --network=default \
    --action=ALLOW \
    --rules=tcp:11311,tcp:33333-34000,udp:7400-7500 \
    --source-ranges=JETSON_IP/32
```

### 2. Environment Variables

**Add to GCP VM ~/.bashrc:**
```bash
# ROS2 Humble
source /opt/ros/humble/setup.bash
source ~/eternal_ws/install/setup.bash
source ~/ros1_bridge_ws/install/setup.bash

# ROS1 Network Configuration (for bridge)
export ROS_MASTER_URI=http://JETSON_IP:11311
export ROS_IP=$(hostname -I | awk '{print $1}')
export ROS_HOSTNAME=$(hostname)

# ROS2 Network Configuration
export ROS_DOMAIN_ID=0
export ROS_LOCALHOST_ONLY=0
```

**Add to Jetson ~/.bashrc:**
```bash
# ROS1 Noetic
source /opt/ros/noetic/setup.bash
source ~/ws3/devel/setup.bash

# Network Configuration
export ROS_IP=JETSON_IP
export ROS_MASTER_URI=http://JETSON_IP:11311
export ROS_HOSTNAME=JETSON_IP
```

### 3. Bridge Build Process

The `bridge_setup.sh` script:

1. **Installs minimal dependencies** (no full ROS1 Noetic)
2. **Clones ros1_bridge** (humble branch)
3. **Clones ROS1 message packages** (common_msgs, std_msgs, geometry_msgs)
4. **Builds from source** using colcon
5. **Creates environment setup script**

**Build time:** ~10-15 minutes on GCP VM
**Disk space:** ~2GB

**What gets built:**
- ros1_bridge package
- Minimal ROS1 message definitions
- Message type mappings (ROS1 ↔ ROS2)

**What does NOT get installed:**
- Full ROS1 Noetic binaries
- ROS1 desktop packages
- Gazebo Classic

---

## Usage Guide

### Launching System

**Full Automated Launch:**
```bash
bash ~/full_system_launch.sh
```

This script:
1. Launches Jetson hardware nodes via SSH
2. Starts ros1_bridge
3. Launches Nav2 stack
4. Opens RViz2
5. Runs system health check

**Manual Launch (Recommended for debugging):**

**Terminal 1 - Jetson Hardware:**
```bash
bash ~/jetson_control.sh
# Or manually on Jetson:
roscore &
roslaunch ldlidar_sl_ros ld06.launch &
roslaunch nox_robot nox_bringup.launch &
```

**Terminal 2 - Bridge:**
```bash
bash ~/launch_bridge.sh
# Watch for: "Passing message from ROS1 to ROS2"
```

**Terminal 3 - Nav2:**
```bash
source ~/eternal_ws/install/setup.bash
ros2 launch scuttle_navigation2 navigation_launch.py use_sim_time:=false
```

**Terminal 4 - Visualization:**
```bash
ros2 run rviz2 rviz2
# Add displays: LaserScan (/scan), Map, RobotModel
```

### Verification Commands

```bash
# Run comprehensive tests
bash ~/verify_bridge.sh

# Quick checks:
# Check ROS2 topics (should see /scan, /odom, /cmd_vel)
ros2 topic list

# Check topic data
ros2 topic echo /scan --once

# Check bridge node
ros2 node list | grep bridge

# Check topic rates
ros2 topic hz /scan

# Check latency
ping JETSON_IP
```

### Testing Robot Control

**Manual Teleop:**
```bash
# Install teleop if not present
sudo apt install ros-humble-teleop-twist-keyboard

# Control robot
ros2 run teleop_twist_keyboard teleop_twist_keyboard
# Use i, j, l, , keys
```

**Navigation Goal (Example):**
```bash
# Send goal 2m forward
ros2 topic pub --once /goal_pose geometry_msgs/msg/PoseStamped \
  '{header: {frame_id: "map"}, 
    pose: {position: {x: 2.0, y: 0.0, z: 0.0}, 
           orientation: {w: 1.0}}}'
```

**Check Odometry:**
```bash
ros2 topic echo /odom
```

---

## Troubleshooting

### Problem 1: Bridge can't connect to ROS1 Master

**Symptoms:**
```
ERROR: Cannot reach Jetson ROS1 master at 192.168.1.X:11311
```

**Solutions:**

1. **Check Jetson roscore is running:**
```bash
ssh user@JETSON_IP
rosnode list
# Should see /rosout
```

2. **Test port connectivity:**
```bash
telnet JETSON_IP 11311
# Should connect successfully
```

3. **Use SSH tunnel (if direct fails):**
```bash
# Create tunnel
bash ~/ssh_tunnel.sh

# Update bridge environment
export ROS_MASTER_URI=http://localhost:11311

# Restart bridge
bash ~/launch_bridge.sh
```

4. **Check firewall:**
```bash
sudo ufw status
# Should show: 11311/tcp ALLOW from JETSON_IP
```

### Problem 2: Topics not bridging

**Symptoms:**
```
ros2 topic list  # /scan missing
```

**Solutions:**

1. **Check topic exists on ROS1:**
```bash
export ROS_MASTER_URI=http://JETSON_IP:11311
rostopic list | grep scan
rostopic hz /scan
```

2. **Check message type compatibility:**
```bash
ros2 run ros1_bridge dynamic_bridge --print-pairs | grep LaserScan
# Should show: sensor_msgs/LaserScan (ROS1) <=> sensor_msgs/msg/LaserScan (ROS2)
```

3. **Restart bridge with verbose output:**
```bash
killall dynamic_bridge
ros2 run ros1_bridge dynamic_bridge --bridge-all-topics -v
# Watch for error messages
```

4. **Check topic name mapping:**
```bash
# ROS1 side
rostopic list

# ROS2 side
ros2 topic list

# Should match (without /msg/ namespace differences)
```

### Problem 3: High latency / dropped messages

**Symptoms:**
```
ros2 topic hz /scan
# Shows <5 Hz (should be ~10-15 Hz)
```

**Solutions:**

1. **Check network latency:**
```bash
ping -c 100 JETSON_IP
# Should be <50ms average
```

2. **Reduce LiDAR scan rate on Jetson:**
```bash
# Edit launch file on Jetson:
nano ~/ws3/src/ldlidar_sl_ros/launch/ld06.launch
# Change scan_rate from 10 to 5
```

3. **Check bridge CPU usage:**
```bash
top -p $(pgrep dynamic_bridge)
# Should be <50% CPU
```

4. **Use SSH tunnel for stable connection:**
```bash
bash ~/ssh_tunnel.sh
# Reduces dropped packets
```

### Problem 4: TF transform errors

**Symptoms:**
```
[WARN] TF extrapolation error
```

**Solutions:**

1. **Verify use_sim_time is false:**
```bash
grep -r "use_sim_time" ~/eternal_ws/src/scuttle_navigation2/config/
# Should show: use_sim_time: false
```

2. **Check TF publishing rate:**
```bash
ros2 topic hz /tf
# Should be >10 Hz
```

3. **Synchronize clocks (if large difference):**
```bash
# On both machines:
sudo apt install chrony
sudo systemctl start chrony
```

4. **View TF tree:**
```bash
ros2 run tf2_tools view_frames
evince frames.pdf
# Check for missing transforms
```

### Problem 5: Nav2 can't see obstacles

**Symptoms:**
- Robot drives through walls in RViz
- No obstacles on costmap

**Solutions:**

1. **Check /scan topic:**
```bash
ros2 topic echo /scan --once
# Should show ranges array with values
```

2. **Verify costmap configuration:**
```bash
nano ~/eternal_ws/src/scuttle_navigation2/config/nav2_params.yaml
# Check scan_topic: /scan
# Check robot_base_frame: base_link
```

3. **Check TF from base_link to laser:**
```bash
ros2 run tf2_ros tf2_echo base_link laser
# Should show transform
```

4. **Restart Nav2:**
```bash
pkill -9 -f nav2
ros2 launch scuttle_navigation2 navigation_launch.py use_sim_time:=false
```

### Problem 6: Dynamic bridge crashes

**Symptoms:**
```
[ERROR] ros1_bridge: process has died
```

**Solutions:**

1. **Check for message type mismatches:**
```bash
# View bridge log
journalctl -xe | grep ros1_bridge
```

2. **Rebuild bridge with updated messages:**
```bash
cd ~/ros1_bridge_ws
colcon build --packages-select ros1_bridge --cmake-force-configure
```

3. **Use parameter bridge instead (more stable for specific topics):**
```bash
# Create param file: ~/bridge_params.yaml
topics:
  -
    topic: /scan
    type: sensor_msgs/msg/LaserScan
    queue_size: 10
  -
    topic: /odom
    type: nav_msgs/msg/Odometry
    queue_size: 10
  -
    topic: /cmd_vel
    type: geometry_msgs/msg/Twist
    queue_size: 10

# Launch parameter bridge:
ros2 run ros1_bridge parameter_bridge __params:=~/bridge_params.yaml
```

---

## Performance Optimization

### Network Optimization

1. **Use wired connection** (not WiFi) between GCP and Jetson
2. **Enable QoS for critical topics:**
```python
# In Nav2 node:
qos = QoSProfile(
    reliability=ReliabilityPolicy.RELIABLE,
    durability=DurabilityPolicy.VOLATILE,
    history=HistoryPolicy.KEEP_LAST,
    depth=10
)
```

3. **Compress images (if using camera):**
```bash
# On Jetson:
roslaunch image_transport_plugins republish.launch
```

### Computational Load Distribution

**Run SLAM on GCP VM (more CPU power):**
```bash
# On GCP VM:
ros2 launch slam_toolbox online_async_launch.py \
    use_sim_time:=false

# Disable SLAM on Jetson
```

**Run motion planning on GCP, local control on Jetson:**
- Global planner: GCP VM (Nav2)
- Local controller: Could run on Jetson for lower latency
- Requires parameter bridge configuration

### Bridge Optimization

**Use specific topic list** (instead of --bridge-all-topics):
```bash
# More efficient:
ros2 run ros1_bridge dynamic_bridge \
    --topic /scan:sensor_msgs/msg/LaserScan \
    --topic /odom:nav_msgs/msg/Odometry \
    --topic /cmd_vel:geometry_msgs/msg/Twist
```

---

## Alternative Configuration: SSH Tunnel

If direct ROS_MASTER_URI connection is unstable:

### Setup Persistent Tunnel

```bash
# Create systemd service: /etc/systemd/system/ros-tunnel.service
[Unit]
Description=ROS1 Master SSH Tunnel
After=network.target

[Service]
Type=simple
User=your_username
ExecStart=/usr/bin/ssh -N -L 11311:localhost:11311 user@JETSON_IP
Restart=always
RestartSec=10

[Install]
WantedBy=multi-user.target
```

```bash
sudo systemctl enable ros-tunnel
sudo systemctl start ros-tunnel
```

### Update Bridge Configuration

```bash
# In ~/ros1_bridge_ws/setup_bridge_env.sh:
export ROS_MASTER_URI=http://localhost:11311  # Changed from JETSON_IP
```

---

## Monitoring and Debugging

### Real-time Topic Monitoring

```bash
# Watch all topics
watch -n 1 'ros2 topic list | wc -l'

# Monitor specific topic rate
ros2 topic hz /scan

# Monitor bandwidth
ros2 topic bw /scan

# Echo with timestamps
ros2 topic echo /odom --field header.stamp
```

### Jetson Remote Monitoring

```bash
# View all logs
ssh user@JETSON_IP 'tail -f /tmp/*.log'

# Check CPU usage
ssh user@JETSON_IP 'top -b -n 1 | head -20'

# Check ROS nodes
ssh user@JETSON_IP 'source /opt/ros/noetic/setup.bash && rosnode list'

# Check topics
ssh user@JETSON_IP 'source /opt/ros/noetic/setup.bash && rostopic list'
```

### Bridge Performance Metrics

```bash
# CPU usage
top -p $(pgrep dynamic_bridge)

# Memory usage
ps aux | grep dynamic_bridge

# Network traffic
sudo iftop -i <interface>

# Message latency (requires ros-humble-demo-nodes-cpp)
ros2 topic delay /scan
```

---

## Advanced Configuration

### Custom Message Types

If using custom messages in ws3:

1. **Copy message packages to GCP VM:**
```bash
scp -r user@JETSON_IP:~/ws3/src/custom_msgs ~/ros1_bridge_ws/src/
```

2. **Build with custom messages:**
```bash
cd ~/ros1_bridge_ws
colcon build --packages-up-to custom_msgs
colcon build --packages-select ros1_bridge --cmake-force-configure
```

### Multiple Robots

For multiple robots with same bridge:

```bash
# Set different ROS_DOMAIN_ID per robot
# Robot 1:
export ROS_DOMAIN_ID=0

# Robot 2:
export ROS_DOMAIN_ID=1

# Use namespace remapping
ros2 run ros1_bridge dynamic_bridge --ros-args -r __ns:=/robot1
```

### Service Bridging

For bridging ROS1 services (in addition to topics):

```bash
# List available service pairs
ros2 run ros1_bridge dynamic_bridge --print-pairs --services

# Bridge specific service
ros2 run ros1_bridge parameter_bridge \
    --service /trigger:std_srvs/srv/Trigger
```

---

## File Structure Summary

```
~/
├── bridge_setup.sh              # Initial build script
├── launch_bridge.sh             # Start bridge
├── jetson_control.sh            # Remote Jetson control
├── full_system_launch.sh        # Master launch script
├── network_config.sh            # Network/firewall setup
├── verify_bridge.sh             # Verification tests
├── ssh_tunnel.sh                # SSH tunnel alternative
│
├── ros1_bridge_ws/              # Bridge workspace
│   ├── src/
│   │   ├── ros1_bridge/         # Bridge package
│   │   └── ros1_msgs/           # ROS1 messages
│   ├── install/
│   └── setup_bridge_env.sh      # Environment config
│
└── eternal_ws/                  # ROS2 simulation workspace
    └── src/
        ├── scuttle_navigation2/
        ├── scuttle_description_ros2/
        └── scuttle_gazebo_ros2/
```

---

## FAQ

**Q: Do I need to install ROS Noetic on Ubuntu 22.04?**
A: No. The bridge connects to a REMOTE ROS1 master on the Jetson. No local ROS1 binaries needed.

**Q: Can I run simulation and real hardware simultaneously?**
A: Yes, use different ROS_DOMAIN_ID values:
- Real hardware: ROS_DOMAIN_ID=0
- Simulation: ROS_DOMAIN_ID=1

**Q: What if my Jetson uses RPLiDAR instead of LDLiDAR?**
A: The jetson_control.sh script tries both. Just ensure your launch file exists in ~/ws3.

**Q: Can I run Nav2 on Jetson instead of GCP?**
A: Not recommended. Nav2 requires ROS2, and installing ROS2 on Jetson alongside ROS1 is complex. Current architecture leverages GCP's compute power.

**Q: How do I switch back to simulation?**
A: Stop bridge, kill Jetson nodes, restart Gazebo:
```bash
killall dynamic_bridge
ssh user@JETSON_IP 'killall roslaunch roscore'
export ROS_DOMAIN_ID=1
ros2 launch scuttle_gazebo_ros2 warehouse_launch.py
```

**Q: What if I get "Cannot find ROS1 message types"?**
A: Rebuild bridge:
```bash
cd ~/ros1_bridge_ws
rm -rf build install
bash ~/bridge_setup.sh
```

---

## Success Checklist

Before proceeding with full system:

- [ ] SSH key authentication to Jetson works
- [ ] Can ping Jetson from GCP VM (<50ms latency)
- [ ] Firewall allows ports 11311, 33333-34000
- [ ] ros1_bridge built successfully
- [ ] Bridge can print message pairs: `ros2 run ros1_bridge dynamic_bridge --print-pairs`
- [ ] Jetson roscore accessible: `curl http://JETSON_IP:11311`
- [ ] Jetson topics visible: `rostopic list` (with ROS_MASTER_URI set)
- [ ] Bridge shows bridged topics: `ros2 topic list` includes /scan, /odom
- [ ] Can echo LiDAR data: `ros2 topic echo /scan --once`
- [ ] Can send cmd_vel: `ros2 topic pub /cmd_vel ...`
- [ ] Nav2 launches without errors
- [ ] RViz2 shows robot and laser scan

---

## Support and Resources

**ROS1 Bridge Documentation:**
- https://github.com/ros2/ros1_bridge

**Nav2 Documentation:**
- https://navigation.ros.org/

**Troubleshooting:**
1. Check logs: `journalctl -xe | grep ros`
2. Verify environment: `printenv | grep ROS`
3. Test connectivity: `bash ~/verify_bridge.sh`
4. Monitor topics: `watch -n 1 ros2 topic list`

**Common Issues Database:**
- Bridge crashes: Rebuild with `--cmake-force-configure`
- No topics: Check ROS_MASTER_URI and firewall
- High latency: Use SSH tunnel or reduce scan rate
- TF errors: Verify use_sim_time:=false

---

**Created:** 2025-12-04
**Version:** 1.0
**Tested on:** Ubuntu 22.04 + ROS2 Humble, Jetson Nano Ubuntu 20.04 + ROS1 Noetic
