# ETERNAL_WS - Software Architecture

## System Overview
**Platform:** ROS2 Humble | **Robot:** SCUTTLE Differential Drive | **Purpose:** Autonomous Navigation & QR Scanning Competition

---

## 1. SYSTEM LAYERS

```
┌─────────────────────────────────────────────────────────────────┐
│                    APPLICATION LAYER                             │
│  ┌──────────────────────────────────────────────────────────┐   │
│  │  Competition Mission Controller                           │   │
│  │  • competition_waypoint_navigator.py                      │   │
│  │  • waypoint_validator.py                                  │   │
│  │  • Checkpoint save/resume system                          │   │
│  └──────────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────┘
                              ↓
┌─────────────────────────────────────────────────────────────────┐
│                  PERCEPTION & SCANNING LAYER                     │
│  ┌──────────────────────────────────────────────────────────┐   │
│  │  QR Detection & Processing Pipeline                       │   │
│  │  • vertical_scanner.py (Camera servo control)             │   │
│  │  • qr_scanner.py (Pyzbar detection)                       │   │
│  │  • Direction-based scanning (UP/DOWN by waypoint)         │   │
│  └──────────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────┘
                              ↓
┌─────────────────────────────────────────────────────────────────┐
│                  NAVIGATION LAYER (Nav2 Stack)                   │
│  ┌─────────────────────┬──────────────────┬─────────────────┐   │
│  │  SLAM & Mapping     │   Path Planning  │   Control       │   │
│  │  • slam_toolbox     │   • Planner Srv  │   • DWB Ctrl    │   │
│  │  • map_server       │   • NavfnPlanner │   • Costmaps    │   │
│  │  • amcl (optional)  │   • bt_navigator │   • Recovery    │   │
│  └─────────────────────┴──────────────────┴─────────────────┘   │
└─────────────────────────────────────────────────────────────────┘
                              ↓
┌─────────────────────────────────────────────────────────────────┐
│                    ROBOT ABSTRACTION LAYER                       │
│  ┌──────────────────────────────────────────────────────────┐   │
│  │  Robot State Publisher                                    │   │
│  │  • URDF/Xacro Model (scuttle.xacro)                       │   │
│  │  • TF Tree Management                                     │   │
│  │  • Joint State Publisher                                  │   │
│  └──────────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────┘
                              ↓
┌─────────────────────────────────────────────────────────────────┐
│                    SENSOR & ACTUATOR LAYER                       │
│  ┌──────────────────┬──────────────────┬──────────────────┐    │
│  │  LiDAR Sensor    │   Odometry       │   Camera Servo   │    │
│  │  • RPLidar A1    │   • /odom topic  │   • /servo_pos   │    │
│  │  • /scan topic   │   • Wheel encod. │   • Tilt control │    │
│  │  • 180° front    │   • Diff. drive  │   • 0-180° range │    │
│  └──────────────────┴──────────────────┴──────────────────┘    │
└─────────────────────────────────────────────────────────────────┘
                              ↓
┌─────────────────────────────────────────────────────────────────┐
│                   SIMULATION LAYER (Optional)                    │
│  ┌──────────────────────────────────────────────────────────┐   │
│  │  Gazebo Classic                                           │   │
│  │  • warehouse.world                                        │   │
│  │  • Robot physics simulation                               │   │
│  │  • Sensor simulation (/scan, /odom, /camera)             │   │
│  └──────────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────┘
```

---

## 2. ROS2 PACKAGE STRUCTURE

### **scuttle_description_ros2**
**Purpose:** Robot model definition
- **URDF/Xacro Files:**
  - `scuttle.xacro` - Main robot description
  - LiDAR: 27cm height, 180° front scan (-90° to +90°)
  - Differential drive base (600mm × 450mm)
  - Camera servo joint
- **Meshes:** STL/DAE files for Gazebo visualization

### **scuttle_gazebo_ros2**
**Purpose:** Simulation environment
- **Launch Files:**
  - `warehouse_launch.py` - Competition warehouse world
  - `empty_world_launch.py` - Testing environment
  - `robot_state_publisher.launch.py` - URDF loading
- **Worlds:** 
  - `warehouse.world` - 4.2m × 6.2m competition arena

### **scuttle_navigation2**
**Purpose:** Autonomous navigation & mission execution
- **Configuration:**
  - `nav2_params.yaml` - Real robot parameters (0.2 m/s)
  - `nav2_params_competition.yaml` - Optimized for competition
  - `mapper_params_online_async.yaml` - SLAM Toolbox config
  - `waypoints.yaml` - Mission waypoint definitions
  
- **Launch Files:**
  - `warehouse_mission.launch.py` - Full competition stack
  - `navigation_launch.py` - Nav2 stack only
  - `localization_launch.py` - Map server + AMCL
  - `online_async_launch.py` - SLAM Toolbox launcher

- **Scripts:**
  - `competition_waypoint_navigator.py` - Mission controller
  - `vertical_scanner.py` - Camera servo + QR detection
  - `qr_scanner.py` - Pyzbar QR code processing
  - `waypoint_validator.py` - Geotag validation tool

### **scuttle_bringup_ros2**
**Purpose:** Hardware drivers & sensor integration
- Motor controller interface
- Sensor data publishers
- Hardware abstraction

---

## 3. DATA FLOW ARCHITECTURE

### **Navigation Pipeline**
```
Map File (warehouse_map.yaml)
         ↓
    Map Server → /map
         ↓
    AMCL (Localization) → /amcl_pose
         ↓                     ↓
Waypoint Navigator ← → Planner Server → /plan
         ↓                     ↓
         ↓              Controller Server → /cmd_vel
         ↓                     ↓
         └──────→ Robot Base (Motors)
```

### **Scanning Pipeline**
```
Waypoint Reached Event
         ↓
competition_waypoint_navigator.py
         ↓ (publishes to /scan_trigger)
vertical_scanner.py
         ↓ (controls /servo_pos)
Camera Servo Moves (0-180°)
         ↓ (captures /camera/image_raw)
QR Detection (Pyzbar)
         ↓ (publishes to /qr_detections)
Data Processing & Validation
         ↓
Save to Results (rack_id + contents)
```

### **Topic Communication**
```
┌─────────────────────────────────────────────────────┐
│  SENSOR TOPICS                                       │
├─────────────────────────────────────────────────────┤
│  /scan             sensor_msgs/LaserScan (180°)     │
│  /odom             nav_msgs/Odometry                │
│  /camera/image_raw sensor_msgs/Image               │
│  /tf               tf2_msgs/TFMessage               │
│  /tf_static        tf2_msgs/TFMessage               │
│  /joint_states     sensor_msgs/JointState           │
└─────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────┐
│  CONTROL TOPICS                                      │
├─────────────────────────────────────────────────────┤
│  /cmd_vel          geometry_msgs/Twist              │
│  /servo_pos        std_msgs/Float64                 │
└─────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────┐
│  NAVIGATION TOPICS                                   │
├─────────────────────────────────────────────────────┤
│  /map              nav_msgs/OccupancyGrid            │
│  /plan             nav_msgs/Path                    │
│  /amcl_pose        geometry_msgs/PoseWithCov...     │
│  /goal_pose        geometry_msgs/PoseStamped        │
└─────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────┐
│  APPLICATION TOPICS                                  │
├─────────────────────────────────────────────────────┤
│  /scan_trigger     std_msgs/String (JSON)           │
│  /qr_detections    std_msgs/String (JSON)           │
│  /scan_complete    std_msgs/Bool                    │
└─────────────────────────────────────────────────────┘
```

---

## 4. KEY ALGORITHMS & PARAMETERS

### **Navigation Configuration**
- **Linear Velocity:** 0.2 m/s (real robot), 0.3 m/s (optimal sim)
- **Angular Velocity:** 0.4 rad/s
- **Goal Tolerance:** 0.15m (15cm)
- **Planner:** NavfnPlanner with A* (tolerance: 2.0m)
- **Controller:** DWB Controller (30 Hz)
- **Costmap Inflation:** 0.10m (tight space navigation)
- **Raytrace Range:** Local 3.0m, Global 3.5m

### **SLAM Configuration**
- **Algorithm:** slam_toolbox (online async)
- **Update Frequency:** Real-time mapping
- **Loop Closure:** Enabled
- **Map Resolution:** 0.05 m/pixel

### **Scanning Logic**
- **Odd Waypoints (1,3,5,7,9):** Scan UP (0° → 180°, bottom to top)
- **Even Waypoints (2,4,6,8,10):** Scan DOWN (180° → 0°, top to bottom)
- **Servo Speed:** Configurable step delay
- **QR Detection:** Pyzbar library with contour validation

---

## 5. COMMUNICATION PROTOCOLS

### **ROS2 Middleware**
- **DDS Implementation:** FastRTPS / CycloneDDS
- **Domain ID:** 0
- **QoS Profiles:**
  - Sensor data: BEST_EFFORT
  - Navigation commands: RELIABLE
  - Map data: TRANSIENT_LOCAL

### **ROS1/ROS2 Bridge (For Real Robot)**
- **Bridge Type:** dynamic_bridge
- **ROS1 Side:** Noetic (Jetson Nano)
- **ROS2 Side:** Humble (Ubuntu 22.04)
- **Tunneling:** SSH reverse tunnel (localhost:11311)

---

## 6. SYSTEM STARTUP SEQUENCE

### **Simulation Mode**
```bash
# Terminal 1: Launch Gazebo + Robot
ros2 launch scuttle_gazebo_ros2 warehouse_launch.py

# Terminal 2: Launch Navigation Stack
ros2 launch scuttle_navigation2 warehouse_mission.launch.py

# Terminal 3: Start Mission
ros2 run scuttle_navigation2 competition_waypoint_navigator.py
```

### **Real Robot Mode**
```bash
# Jetson (ROS1): Start sensors & bridge
roslaunch nox nox_bringup.launch
roslaunch nox nox_slam.launch

# Ubuntu VM (ROS2): Start bridge
~/ros1_bridge/start_bridge_for_nav.sh

# Ubuntu VM (ROS2): Launch Nav2
ros2 launch scuttle_navigation2 navigation_launch.py use_sim_time:=False

# Ubuntu VM (ROS2): Start Mission
ros2 run scuttle_navigation2 competition_waypoint_navigator.py
```

---

## 7. SAFETY & RECOVERY MECHANISMS

### **Navigation Safety**
- **Obstacle Detection:** LiDAR-based costmaps
- **Stuck Detection:** Goal timeout (120s per waypoint)
- **Recovery Behaviors:** Rotation, backup, wait
- **Emergency Stop:** `/cmd_vel` timeout watchdog

### **Mission Safety**
- **Max Mission Time:** 1200s (20 minutes)
- **Checkpoint System:** Progress saved every waypoint
- **Resume Capability:** `--resume` flag from last checkpoint
- **Graceful Shutdown:** Stop command saves state

---

## 8. CONFIGURATION FILES

### **Maps**
- `maps/warehouse_map.yaml` - Occupancy grid metadata
- `maps/warehouse_map.pgm` - 84×124 pixel map (4.2m × 6.2m)

### **Parameters**
- `config/nav2_params.yaml` - Real robot navigation
- `config/nav2_params_competition.yaml` - Competition tuning
- `config/waypoints.yaml` - Mission waypoints (10 racks)

### **URDF**
- `urdf/scuttle.xacro` - Robot description
  - Base dimensions: 600mm × 450mm × 110mm
  - LiDAR height: 270mm (with 130mm mount)
  - Wheel radius: 65mm, separation: 235mm

---

## 9. EXTERNAL DEPENDENCIES

### **ROS2 Packages**
- `nav2_bringup` - Navigation stack
- `slam_toolbox` - SLAM algorithms
- `gazebo_ros` - Simulation interface
- `robot_state_publisher` - TF management
- `joint_state_publisher` - Joint control

### **Python Libraries**
- `pyzbar` - QR code detection
- `opencv-python` (cv2) - Image processing
- `numpy` - Numerical operations
- `yaml` - Configuration parsing

---

## 10. PERFORMANCE METRICS

### **Navigation**
- **Avg Speed:** 0.2 m/s
- **Path Planning Time:** < 1s per goal
- **Goal Reach Accuracy:** ±15cm
- **Max Map Size:** 10m × 10m

### **Scanning**
- **QR Detection Rate:** ~5 Hz (200ms per frame)
- **Servo Scan Time:** 5-10s per rack (configurable)
- **Detection Confidence:** Pyzbar quality threshold

### **System**
- **CPU Usage:** ~40% (Nav2 + SLAM)
- **Memory:** ~2GB RAM
- **Topic Latency:** < 50ms (sensor to control)

---

## DIAGRAMS LEGEND
```
┌─────┐
│ Box │   = Component/Module/Package
└─────┘

   ↓      = Data flow direction

  ←→      = Bidirectional communication

• Bullet  = Sub-component or feature
```

---

**Document Version:** 1.0  
**Last Updated:** December 5, 2025  
**System:** eternal_ws ROS2 Humble
