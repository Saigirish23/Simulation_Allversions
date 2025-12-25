# Quick Start Guide - Portable ros_workspace

## ✅ Setup on Any System (No User-Specific Paths!)

### 1. Copy/Clone Workspace
```bash
# Works from any location
cd ~/projects/  # or anywhere
cp -r ros_workspace .
cd ros_workspace
```

### 2. Build
```bash
colcon build --symlink-install
source install/setup.bash
```

### 3. Create Required Directories (if missing)
```bash
mkdir -p maps config
```

### 4. Run Competition Mission
```bash
ros2 launch warehouse_robot_bringup warehouse_mission.launch.py
```

---

## 📁 File Locations (Automatic)

All files are saved **relative to workspace root**:

```
ros_workspace/           ← Your workspace (can be anywhere)
├── maps/
│   ├── warehouse_map.yaml    ← Maps saved here
│   └── warehouse_map.pgm
├── config/
│   └── waypoints.yaml        ← Waypoints saved here
├── checkpoint.json           ← Mission progress
└── scanned_qrs.json          ← QR detections
```

---

## 🗺️ Mapping Phase

### Create New Map
```bash
# Start mapping
ros2 launch warehouse_robot_bringup warehouse_mission.launch.py mode:=mapping

# Drive around (in another terminal)
ros2 run teleop_twist_keyboard teleop_twist_keyboard

# Record waypoints while driving
ros2 run warehouse_scanning geotagging.py

# Save map when done
ros2 run nav2_map_server map_saver_cli -f maps/warehouse_map
```

**Output files:**
- `maps/warehouse_map.yaml` - Map metadata
- `maps/warehouse_map.pgm` - Occupancy grid image
- `config/waypoints.yaml` - Recorded rack positions

---

## 🤖 Competition Mission

### Standard Run
```bash
cd ros_workspace
source install/setup.bash
ros2 launch warehouse_robot_bringup warehouse_mission.launch.py
```

### Resume from Checkpoint
```bash
ros2 launch warehouse_robot_bringup warehouse_mission.launch.py resume:=True
```

### Custom Map Location (if needed)
```bash
ros2 launch warehouse_robot_bringup warehouse_mission.launch.py \
    map_file:=/custom/path/map.yaml
```

---

## 🖥️ HMI Dashboard

### Backend
```bash
cd ros_workspace/src/warehouse_hmi/backend
python3 ros2_bridge.py
# Server starts on http://localhost:3001
```

### Frontend
```bash
cd ros_workspace/src/warehouse_hmi/frontend
npm install  # First time only
npm run dev
# Opens http://localhost:5173
```

---

## 📊 Output Files

### checkpoint.json
```json
{
  "waypoint_index": 5,
  "elapsed_time": 543.2,
  "completed_waypoints": [0, 1, 2, 3, 4],
  "racks_scanned": 5,
  "total_qr_detected": 23
}
```

### scanned_qrs.json
```json
[
  {
    "rack_id": "R01",
    "shelf_id": "S3",
    "item_code": "ITM7849",
    "timestamp": "2025-12-06T14:23:45",
    "height_cm": 120.5
  }
]
```

### config/waypoints.yaml
```yaml
waypoints:
  - id: "R01"
    name: "Rack 1"
    position: {x: 2.5, y: 1.2, z: 0.0}
    orientation: {x: 0, y: 0, z: 0.707, w: 0.707}
    validation:
      distance_to_rack: 0.18
      parallel_tolerance: 3.2
```

---

## 🔧 Customization (Optional)

### Override Waypoints File
```bash
ros2 run warehouse_navigation path_planner.py \
    --ros-args -p waypoints_file:=/custom/waypoints.yaml
```

### Override QR Log File
```bash
ros2 run warehouse_scanning qr_code_scanner.py \
    --ros-args -p json_file:=/custom/qr_log.json
```

### Override Checkpoint File
```bash
ros2 run warehouse_navigation path_planner.py \
    --ros-args -p checkpoint_file:=/custom/checkpoint.json
```

---

## 🐳 Docker Deployment (Optional)

The workspace is now Docker-friendly:

```dockerfile
FROM ros:humble

# Copy workspace (no user-specific paths!)
COPY ros_workspace /workspace/ros_workspace

WORKDIR /workspace/ros_workspace

# Build
RUN . /opt/ros/humble/setup.sh && \
    colcon build --symlink-install

# Run
CMD . install/setup.bash && \
    ros2 launch warehouse_robot_bringup warehouse_mission.launch.py
```

---

## ✅ Verification

### Check Portability
```bash
cd ros_workspace
grep -r "b24me1066" src/ config/ 2>/dev/null
# Should return no results
```

### Test Map Saving
```bash
cd ros_workspace
ros2 run nav2_map_server map_saver_cli -f maps/test
ls -la maps/
# Should see test.yaml and test.pgm
```

### Test Paths
```bash
cd ros_workspace
python3 << EOF
import yaml
with open('src/warehouse_navigation/config/nav2_params.yaml') as f:
    params = yaml.safe_load(f)
# Should NOT contain /home/b24me1066
print("Map path:", params)
EOF
```

---

## 🎯 Competition Checklist

- [ ] Maps created and saved to `maps/`
- [ ] Waypoints recorded in `config/waypoints.yaml`
- [ ] Test run completed successfully
- [ ] Checkpoint system tested (pause & resume)
- [ ] QR scanning verified (check `scanned_qrs.json`)
- [ ] HMI dashboard connected (see real-time data)
- [ ] No hardcoded paths in any files

---

**Status: READY FOR COMPETITION ON ANY SYSTEM! 🏆**
