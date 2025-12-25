# Warehouse HMI Backend - Required Topic Subscriptions

## Purpose
This document specifies all ROS 2 topics that the warehouse_hmi backend must subscribe to for real-time monitoring and control of the warehouse robot competition mission.

---

## 1. Mission Status Topics

### `/mission/status` 
**Message Type:** `warehouse_msgs/msg/MissionStatus`  
**Frequency:** 1 Hz  
**Purpose:** Overall mission progress and state

**Fields to Display:**
```python
{
    'mission_active': bool,           # Mission running status
    'current_waypoint': int,          # Current waypoint number (1-10)
    'total_waypoints': int,           # Total waypoints (10)
    'progress_percent': float,        # 0-100% completion
    'elapsed_seconds': float,         # Current session time
    'cumulative_seconds': float,      # Total time including restarts
    'remaining_seconds': float,       # Time until 20-min timeout
    'time_warning': bool,             # True if <5 minutes remaining
    'racks_completed': int,           # Number of racks scanned (0-10)
    'total_qr_detected': int,         # Total QR codes found
    'current_rack_id': str,           # Currently processing rack (e.g., "R03")
    'mission_state': str              # "idle", "navigating", "scanning", "complete", "aborted"
}
```

**Dashboard Display:**
- Progress bar (0-100%)
- Timer display (MM:SS format, red if <5 min)
- Rack completion counter (X/10)
- QR code counter (total detected)
- Current state indicator with color coding

---

## 2. Waypoint Status Topics

### `/waypoint/status`
**Message Type:** `warehouse_msgs/msg/WaypointStatus`  
**Frequency:** 5 Hz (when active)  
**Purpose:** Detailed status of current waypoint navigation

**Fields to Display:**
```python
{
    'waypoint_id': int,                # 1-10
    'waypoint_name': str,              # "Rack R01", "Rack R02", etc.
    'target_pose': {                   # Target position
        'position': {'x': float, 'y': float, 'z': float},
        'orientation': {'x': float, 'y': float, 'z': float, 'w': float}
    },
    'status': str,                     # "pending", "navigating", "validating", "scanning", "complete", "failed"
    'distance_to_target': float,       # Meters remaining to target
    'position_error': float,           # Validation position error (meters)
    'orientation_error': float,        # Validation orientation error (degrees)
    'retry_count': int                 # Number of retry attempts (0-3)
}
```

**Dashboard Display:**
- Waypoint list with status icons (✓ complete, → active, ○ pending, ✗ failed)
- Distance remaining (meters, 1 decimal place)
- Retry counter for current waypoint
- Validation errors when in "validating" state

---

## 3. QR Detection Topics

### `/qr_detections`
**Message Type:** `warehouse_msgs/msg/QRDetection`  
**Frequency:** Variable (when QR detected)  
**Purpose:** Individual QR code detection events

**Fields to Display:**
```python
{
    'rack_id': str,          # "R01" - "R10"
    'shelf_id': str,         # "S1", "S2", etc.
    'item_code': str,        # "ITM001", "ITM430", etc.
    'full_code': str,        # Complete QR string (e.g., "R03_S2_ITM430")
    'height_cm': float,      # Height at detection (20-150 cm)
    'pose': {                # 3D position in map frame
        'position': {'x': float, 'y': float, 'z': float},
        'orientation': {'x': float, 'y': float, 'z': float, 'w': float}
    },
    'timestamp': str         # "2025-12-06 14:35:22"
}
```

**Dashboard Display:**
- Real-time QR detection feed (latest 10 detections)
- Table view: Rack | Shelf | Item Code | Height | Timestamp
- Visual alert/flash on new detection
- Filter by rack_id for per-rack view

---

## 4. Navigation Topics

### `/plan` (from Nav2 Planner)
**Message Type:** `nav_msgs/msg/Path`  
**Frequency:** Variable (on path updates)  
**Purpose:** Planned path trajectory

**Dashboard Display:**
- Path visualization on map (line overlay)
- Path length in meters
- Estimated time to goal

### `/cmd_vel` (from Nav2 Controller)
**Message Type:** `geometry_msgs/msg/Twist`  
**Frequency:** 20 Hz  
**Purpose:** Current velocity commands

**Fields to Monitor:**
```python
{
    'linear': {'x': float, 'y': float, 'z': float},   # m/s
    'angular': {'x': float, 'y': float, 'z': float}   # rad/s
}
```

**Dashboard Display:**
- Linear velocity gauge (0-0.3 m/s)
- Angular velocity gauge (-1.0 to +1.0 rad/s)
- Motion state: "Moving", "Rotating", "Stopped"

---

## 5. Sensor Topics

### `/scan` (LiDAR)
**Message Type:** `sensor_msgs/msg/LaserScan`  
**Frequency:** 10 Hz  
**Purpose:** LiDAR obstacle detection

**Dashboard Display:**
- Minimum obstacle distance (front ±15°)
- Obstacle proximity alert (if <30cm)
- LiDAR health status (timeout if no data >2 sec)

### `/odom` (Odometry)
**Message Type:** `nav_msgs/msg/Odometry`  
**Frequency:** 20-50 Hz  
**Purpose:** Robot position and velocity

**Fields to Display:**
```python
{
    'pose': {
        'position': {'x': float, 'y': float, 'z': float},
        'orientation': {'x': float, 'y': float, 'z': float, 'w': float}
    },
    'twist': {
        'linear': {'x': float, 'y': float, 'z': float},
        'angular': {'x': float, 'y': float, 'z': float}
    }
}
```

**Dashboard Display:**
- Robot position on map overlay
- Current speed readout

### `/camera/image_raw` (Camera)
**Message Type:** `sensor_msgs/msg/Image`  
**Frequency:** 30 Hz  
**Purpose:** Live camera feed

**Dashboard Display:**
- Live video stream (during scanning phase)
- QR detection bounding boxes overlay
- Camera height indicator (current Z position)

---

## 6. Emergency & Safety Topics

### `/emergency_stop/status`
**Message Type:** `std_msgs/msg/Bool`  
**Frequency:** 50 Hz  
**Purpose:** E-stop activation state

**Dashboard Display:**
- Large RED indicator when active
- Audio/visual alert on activation
- Stop button highlight

### `/diagnostics`
**Message Type:** `diagnostic_msgs/msg/DiagnosticArray`  
**Frequency:** 1 Hz  
**Purpose:** System health monitoring

**Dashboard Display:**
- Component status list (green/yellow/red indicators)
- Error messages for failed components
- Battery level warning

---

## 7. Vertical Scanner Topics

### `/vertical_scanner/status`
**Message Type:** `std_msgs/msg/String` (JSON)  
**Frequency:** Variable (scan updates)  
**Purpose:** Scanning progress at current rack

**JSON Fields:**
```python
{
    'scan_active': bool,
    'current_height_cm': float,        # 20-150
    'scan_levels_complete': int,       # 0-8
    'scan_levels_total': int,          # 8
    'qr_detected_this_rack': int,
    'scan_progress_percent': float,    # 0-100
    'scan_complete': bool,
    'rack_id': str
}
```

**Dashboard Display:**
- Vertical scan progress bar
- Current height indicator (visual slider)
- QR count for current rack
- Scan level indicators (8 levels, checkmarks on complete)

### `/slider/height_feedback`
**Message Type:** `std_msgs/msg/Float32`  
**Frequency:** 10 Hz  
**Purpose:** Current camera height

**Dashboard Display:**
- Real-time height readout (cm)
- Visual vertical slider position

---

## 8. Checkpoint Topics

### `/checkpoint/saved`
**Message Type:** `std_msgs/msg/String` (JSON)  
**Frequency:** Event-based  
**Purpose:** Checkpoint save confirmation

**JSON Fields:**
```python
{
    'checkpoint_time': str,            # Timestamp
    'waypoint_index': int,
    'racks_completed': list,           # ["R01", "R02", ...]
    'total_qr_scanned': int,
    'cumulative_time': float
}
```

**Dashboard Display:**
- Checkpoint save notification (toast/popup)
- Last checkpoint timestamp
- Resume button availability indicator

---

## 9. Control Topics (for HMI to publish)

### `/mission/start`
**Message Type:** `std_msgs/msg/Bool`  
**Purpose:** Start mission command

### `/mission/abort`
**Message Type:** `std_msgs/msg/Bool`  
**Purpose:** Emergency abort command

### `/mission/pause`
**Message Type:** `std_msgs/msg/Bool`  
**Purpose:** Pause mission (if implemented)

### `/software_estop`
**Message Type:** `std_msgs/msg/Bool`  
**Purpose:** Software emergency stop trigger

---

## 10. Map Visualization Topics

### `/map`
**Message Type:** `nav_msgs/msg/OccupancyGrid`  
**Frequency:** 1 Hz  
**Purpose:** Static warehouse map

**Dashboard Display:**
- 2D map overlay with robot position
- Waypoint markers (numbered 1-10)
- Completed waypoints highlighted

### `/tf` and `/tf_static`
**Message Type:** `tf2_msgs/msg/TFMessage`  
**Frequency:** Variable  
**Purpose:** Transform tree for pose tracking

**Dashboard Display:**
- Robot orientation arrow on map
- Camera position indicator

---

## Backend Implementation Notes

### Recommended Architecture:
```python
class WarehouseHMIBackend:
    def __init__(self):
        # Mission monitoring
        self.mission_status_sub = self.create_subscription(
            MissionStatus, '/mission/status', self.mission_callback, 10
        )
        
        # Waypoint tracking
        self.waypoint_status_sub = self.create_subscription(
            WaypointStatus, '/waypoint/status', self.waypoint_callback, 10
        )
        
        # QR detection feed
        self.qr_detection_sub = self.create_subscription(
            QRDetection, '/qr_detections', self.qr_callback, 10
        )
        
        # Navigation monitoring
        self.cmd_vel_sub = self.create_subscription(
            Twist, '/cmd_vel', self.velocity_callback, 10
        )
        
        # Scanner status
        self.scanner_status_sub = self.create_subscription(
            String, '/vertical_scanner/status', self.scanner_callback, 10
        )
        
        # Safety monitoring
        self.estop_sub = self.create_subscription(
            Bool, '/emergency_stop/status', self.estop_callback, 10
        )
        
        # Sensor health
        self.scan_sub = self.create_subscription(
            LaserScan, '/scan', self.lidar_callback, 10
        )
        
        # Map and localization
        self.map_sub = self.create_subscription(
            OccupancyGrid, '/map', self.map_callback, 10
        )
```

### Data Processing:
- **Buffer recent messages** (last 100 QR detections, last 10 waypoint statuses)
- **Compute derived metrics** (mission ETA, average QR per rack, navigation success rate)
- **Trigger alerts** (time warnings, validation failures, sensor timeouts)
- **WebSocket/REST API** to frontend for real-time updates

### Update Rates:
- **Critical (50 Hz):** E-stop status, cmd_vel
- **High (10 Hz):** Sensor data, scanner height
- **Medium (5 Hz):** Waypoint status
- **Low (1 Hz):** Mission status, diagnostics, map
- **Event-based:** QR detections, checkpoints

### Dashboard Sections:
1. **Header:** Mission timer, progress bar, abort button
2. **Map View:** 2D warehouse map with robot and waypoints
3. **Waypoint List:** Status of all 10 racks
4. **QR Feed:** Live detection stream
5. **Sensors:** LiDAR, odometry, camera status
6. **Scanner:** Vertical position and progress
7. **Logs:** System messages and alerts
8. **Controls:** Start, stop, resume buttons

---

## Testing Commands

### Monitor topics manually:
```bash
# Mission status
ros2 topic echo /mission/status

# QR detections
ros2 topic echo /qr_detections

# Waypoint status
ros2 topic echo /waypoint/status

# Emergency stop
ros2 topic echo /emergency_stop/status
```

### Trigger test events:
```bash
# Publish test mission status
ros2 topic pub /mission/status warehouse_msgs/msg/MissionStatus "{mission_active: true, current_waypoint: 3, progress_percent: 30.0}"

# Trigger software e-stop
ros2 topic pub /software_estop std_msgs/msg/Bool "{data: true}"
```

---

**Backend Implementation:** To be developed based on this specification.  
**Framework Recommendation:** Node.js + Socket.IO, or Python Flask + WebSockets  
**Frontend:** React/Vue dashboard with real-time charts and map visualization
