# 🏆 Competition Quick Start Guide

## ⚡ FAST SETUP (5 Minutes)

### 1. Build Workspace
```bash
cd ~/eternal_ws
source /opt/ros/humble/setup.bash
colcon build --symlink-install
source install/setup.bash
```

### 2. Start Gazebo (Terminal 1)
```bash
ros2 launch scuttle_gazebo_ros2 warehouse_launch.py
```

### 3. Start Localization (Terminal 2)
```bash
ros2 launch scuttle_navigation2 localization_launch.py
```

### 4. Set Initial Pose (Terminal 3)
```bash
ros2 run scuttle_navigation2 set_initial_pose_map.py
```

### 5. Launch Competition Mission (Terminal 3)
```bash
# First time:
ros2 launch scuttle_navigation2 warehouse_mission.launch.py

# Resume from checkpoint:
ros2 launch scuttle_navigation2 warehouse_mission.launch.py resume:=True
```

### 6. Monitor Progress
- **Web Dashboard**: http://localhost:5000/
- **RViz**: Automatically launched
- **Terminal logs**: Real-time status

## 📊 Key Parameters Changed

| Parameter | Old Value | New Value | Reason |
|-----------|-----------|-----------|--------|
| max_vel_x | 0.18 m/s | **1.0 m/s** | Competition speed requirement |
| xy_goal_tolerance | 0.25 m | **0.08 m** | ±10cm accuracy requirement |
| yaw_goal_tolerance | 0.40 rad | **0.15 rad** | Better orientation accuracy |
| obstacle_max_range | 2.5 m | **5.0 m** | 5m detection requirement |
| local_costmap size | 5×5 m | **10×10 m** | Larger sensing area |
| inflation_radius | 0.30 m | **0.15 m** | 10-25cm rack approach |
| robot_radius | 0.22 m | **footprint** | Accurate geometry |
| use_astar | false | **true** | Optimal path planning |

## 🎯 Competition Features

### ✅ Safety Systems
- **Dynamic Speed Control**: 1.0 m/s → 0.3 m/s near obstacles
- **Emergency Stop**: <500ms GPIO-based e-stop
- **WiFi Monitor**: Auto-stop on connection loss

### ✅ Navigation
- **10cm Positioning Accuracy**: Tight goal tolerances
- **Rack Alignment**: 10-25cm distance, ±5° parallel
- **Fast Planning**: A* planner with <3s planning

### ✅ Scanning
- **Vertical Scanner**: 20-180cm height range, ±2cm accuracy
- **QR Detection**: 1920×1080 resolution, format validation
- **Multi-level Scan**: <3 minutes per rack

### ✅ Mission Control
- **Checkpoint System**: Resume after restarts
- **Time Tracking**: 20 minute cumulative limit
- **Progress Monitoring**: Real-time web dashboard

## 🔧 Quick Configuration

### Change Max Speed
Edit: `src/scuttle_navigation2/config/nav2_params_competition.yaml`
```yaml
max_vel_x: 1.0  # Change this value
```

### Update Waypoints
Edit: `config/waypoints_competition.yaml`
```yaml
- id: 1
  name: "Rack_R01"
  x: 0.32
  y: 3.46
  rack_id: "R01"
```

### Configure WiFi Target
Edit: `src/scuttle_navigation2/launch/warehouse_mission.launch.py`
```python
'target_host': '192.168.1.1'  # Your router IP
```

## 📱 Web Dashboard Features

Visit **http://localhost:5000/**

- ✅ Mission progress percentage
- ✅ Time elapsed / remaining
- ✅ QR codes scanned count
- ✅ Live camera feed
- ✅ Filtered QR data by rack
- ✅ Hierarchical rack/shelf/item view

### API Endpoints
- `/status` - Mission status JSON
- `/qrs` - All QR codes
- `/qrs/R01` - Rack R01 codes
- `/qrs/organized` - Organized by hierarchy
- `/video_feed` - Live camera stream

## 🚨 Troubleshooting

### Robot not moving
```bash
# Check Nav2 status
ros2 topic echo /cmd_vel

# Check emergency stop
ros2 topic echo /emergency_stop/status
```

### QR codes not detected
```bash
# Test camera
ros2 run image_tools showimage --ros-args -p image_topic:=/camera/image_raw

# Check scanner
ros2 topic echo /qr_scanner/status
```

### Mission timeout
```bash
# Check elapsed time
ros2 topic echo /mission/status

# View checkpoint
cat ~/eternal_ws/checkpoint.json
```

## 📋 Competition Day Checklist

- [ ] Build and test workspace
- [ ] Calibrate camera (1920×1080)
- [ ] Set correct WiFi router IP
- [ ] Test e-stop button (if using hardware)
- [ ] Initialize checkpoint: `rm checkpoint.json`
- [ ] Verify all 5 rack waypoints
- [ ] Test full mission in simulation
- [ ] Backup workspace: `tar -czf backup.tar.gz eternal_ws/`

## 🏁 Competition Run

```bash
# 1. Start all systems
Terminal 1: ros2 launch scuttle_gazebo_ros2 warehouse_launch.py
Terminal 2: ros2 launch scuttle_navigation2 localization_launch.py
Terminal 3: ros2 launch scuttle_navigation2 warehouse_mission.launch.py

# 2. Monitor via web: http://localhost:5000/

# 3. If interrupted, resume:
ros2 launch scuttle_navigation2 warehouse_mission.launch.py resume:=True
```

## 📞 Support

**Documentation**: `COMPETITION_IMPLEMENTATION_GUIDE.md`
**Configuration**: `nav2_params_competition.yaml`
**Logs**: Check terminal outputs for detailed messages

Good luck! 🚀
