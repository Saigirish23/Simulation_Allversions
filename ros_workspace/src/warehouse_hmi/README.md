# Warehouse HMI Package

## Purpose
Complete web-based dashboard and user interface for monitoring and controlling the warehouse robot during competition.

## Status
✅ **Backend ROS 2 bridge implemented** (`backend/ros2_bridge.py`)  
✅ **Frontend dashboard included** (`frontend/` - React/TypeScript from Eternal_website)

This package provides both backend WebSocket server and frontend web interface for real-time competition monitoring.

---

## Architecture

```
┌──────────────────┐         ┌─────────────────────┐         ┌──────────────────┐
│   ROS 2 Topics   │ ──────> │  ros2_bridge.py     │ <─────> │  React Frontend  │
│  (Competition)   │         │  (Python Backend)   │         │  (Web Browser)   │
└──────────────────┘         └─────────────────────┘         └──────────────────┘
                                      │
                                      │ WebSocket
                                      │ Port 3001
                                      │
                              ┌───────┴────────┐
                              │   SocketIO     │
                              │  Broadcasting  │
                              └────────────────┘
```

## Quick Start

### 1. Install Dependencies

```bash
# Backend Python dependencies
cd ~/ros_workspace/src/warehouse_hmi/backend
pip3 install -r requirements.txt

# Frontend Node.js dependencies
cd ~/ros_workspace/src/warehouse_hmi/frontend
npm install
```

### 2. Build Workspace

```bash
cd ~/ros_workspace
colcon build --packages-select warehouse_hmi
source install/setup.bash
```

### 3. Start Backend (Terminal 1)

```bash
cd ~/ros_workspace/src/warehouse_hmi/backend
python3 ros2_bridge.py
```

### 4. Start Frontend (Terminal 2)

```bash
cd ~/ros_workspace/src/warehouse_hmi/frontend
npm run dev
```

### 5. Open Dashboard

Open browser to: `http://localhost:5173`

---

## Package Contents

### Backend (`backend/`)
- **`ros2_bridge.py`** - Main ROS 2 to WebSocket bridge server
- **`requirements.txt`** - Python dependencies (aiohttp, socketio, cors)
- **`README.md`** - Backend documentation and API reference

### Frontend (`frontend/`)
- **React + TypeScript** dashboard from Eternal_website
- **Vite** dev server and build system
- **Socket.IO client** for real-time data
- **shadcn/ui** components for UI
- **Chart.js** for data visualization
- **Tailwind CSS** for styling

---

## Required Topics for Backend Subscription

The backend must subscribe to the following ROS 2 topics to provide real-time monitoring:

### 1. Mission Monitoring
- **`/mission/status`** (`warehouse_msgs/msg/MissionStatus`) - Overall mission progress, timer, completion status
- **`/waypoint/status`** (`warehouse_msgs/msg/WaypointStatus`) - Current waypoint navigation state

### 2. Detection & Scanning
- **`/qr_detections`** (`warehouse_msgs/msg/QRDetection`) - Individual QR code detection events
- **`/vertical_scanner/status`** (`std_msgs/msg/String`) - Vertical scanning progress (JSON format)
- **`/slider/height_feedback`** (`std_msgs/msg/Float32`) - Current camera height in cm

### 3. Navigation & Control
- **`/cmd_vel`** (`geometry_msgs/msg/Twist`) - Current velocity commands
- **`/plan`** (`nav_msgs/msg/Path`) - Planned path trajectory
- **`/odom`** (`nav_msgs/msg/Odometry`) - Robot position and velocity

### 4. Sensors
- **`/scan`** (`sensor_msgs/msg/LaserScan`) - LiDAR data for obstacle detection
- **`/camera/image_raw`** (`sensor_msgs/msg/Image`) - Live camera feed

### 5. Safety & Diagnostics
- **`/emergency_stop/status`** (`std_msgs/msg/Bool`) - E-stop activation state
- **`/diagnostics`** (`diagnostic_msgs/msg/DiagnosticArray`) - System health monitoring

### 6. Visualization
- **`/map`** (`nav_msgs/msg/OccupancyGrid`) - Warehouse map
- **`/tf`** and **`/tf_static`** (`tf2_msgs/msg/TFMessage`) - Robot pose transforms

---

## Control Topics (Backend Publishes)

The backend publishes to these topics when receiving commands from frontend:

- **`/mission/start`** (`std_msgs/msg/Bool`) - Start mission
- **`/mission/abort`** (`std_msgs/msg/Bool`) - Emergency abort
- **`/mission/pause`** (`std_msgs/msg/Bool`) - Pause mission
- **`/software_estop`** (`std_msgs/msg/Bool`) - Software emergency stop
- **`/software_estop`** (`std_msgs/msg/Bool`) - Software emergency stop

---

## Complete Specification

See **`../../docs/HMI_BACKEND_TOPICS.md`** for:
- Detailed message field descriptions
- Update frequencies for each topic
- Recommended backend architecture
- Dashboard section layout
- Data processing guidelines
- Testing commands

---

## Recommended Implementation Stack

### Backend Options:
1. **Node.js + Express + Socket.IO**
   - Real-time WebSocket communication
   - Easy integration with rclnodejs

2. **Python Flask + WebSockets**
   - Native ROS 2 Python client (rclpy)
   - Flask-SocketIO for real-time updates

3. **FastAPI + WebSockets**
   - Modern Python async framework
   - Built-in WebSocket support

### Frontend Options:
- **React** with real-time charts (Chart.js, Recharts)
- **Vue.js** with real-time visualizations
- **Electron** for desktop application

### Visualization Libraries:
- **ROS2D.js / ROS3D.js** - ROS-specific visualization
- **Leaflet** or **OpenLayers** - Map display
- **D3.js** - Custom charts and graphs
- **Canvas API** - Live camera feed display

---

## Example Backend Structure (Python + Flask)

```python
# backend/app.py
import rclpy
from rclpy.node import Node
from warehouse_msgs.msg import MissionStatus, QRDetection, WaypointStatus
from flask import Flask, render_template
from flask_socketio import SocketIO, emit

app = Flask(__name__)
socketio = SocketIO(app, cors_allowed_origins="*")

class HMIBackend(Node):
    def __init__(self):
        super().__init__('hmi_backend')
        
        # Subscribe to all required topics
        self.mission_sub = self.create_subscription(
            MissionStatus, '/mission/status', self.mission_callback, 10
        )
        self.qr_sub = self.create_subscription(
            QRDetection, '/qr_detections', self.qr_callback, 10
        )
        # ... add all other subscriptions
        
    def mission_callback(self, msg):
        # Forward to WebSocket clients
        socketio.emit('mission_update', {
            'mission_active': msg.mission_active,
            'progress': msg.progress_percent,
            'elapsed': msg.elapsed_seconds,
            'remaining': msg.remaining_seconds,
            # ... all fields
        })
    
    def qr_callback(self, msg):
        socketio.emit('qr_detection', {
            'rack_id': msg.rack_id,
            'shelf_id': msg.shelf_id,
            'item_code': msg.item_code,
            'height': msg.height_cm,
            # ... all fields
        })

@app.route('/')
def index():
    return render_template('dashboard.html')

if __name__ == '__main__':
    rclpy.init()
    backend_node = HMIBackend()
    
    # Run Flask in separate thread
    import threading
    flask_thread = threading.Thread(
        target=lambda: socketio.run(app, host='0.0.0.0', port=5000)
    )
    flask_thread.start()
    
    # Spin ROS node
    rclpy.spin(backend_node)
```

---

## Frontend Dashboard Sections

1. **Mission Control Panel**
   - Start/Stop/Abort buttons
   - Mission timer (countdown)
   - Progress bar (0-100%)
   - Current state indicator

2. **Warehouse Map View**
   - 2D occupancy grid
   - Robot position and orientation
   - Waypoint markers (1-10)
   - Planned path overlay

3. **Waypoint Status List**
   - 10 racks with status icons
   - Current waypoint highlighted
   - Retry counter display
   - Validation errors

4. **QR Detection Feed**
   - Live detection log (scrolling)
   - Table: Rack | Shelf | Item | Height | Time
   - Filter by rack
   - Total count display

5. **Vertical Scanner Panel**
   - Height indicator (visual slider)
   - Scan progress bar
   - Level completion checkboxes (8 levels)
   - QR count for current rack

6. **Live Camera Feed**
   - Real-time video stream
   - QR bounding boxes overlay
   - Height position indicator

7. **Sensor Status Panel**
   - LiDAR: Min distance, health
   - Odometry: Position, velocity
   - Camera: Status, FPS
   - Battery level (if available)

8. **Navigation Status**
   - Current velocity (linear/angular)
   - Distance to goal
   - Path length
   - Obstacle proximity alert

9. **Safety & Alerts**
   - Emergency stop indicator (RED when active)
   - Time warning (<5 min)
   - Sensor timeout alerts
   - Validation failure notifications

10. **System Logs**
    - Recent events (timestamped)
    - Error messages
    - Checkpoint saves
    - Mission milestones

---

## Development Workflow

1. **Setup Backend:**
   ```bash
   cd ~/ros_workspace/src/warehouse_hmi/backend
   pip3 install flask flask-socketio rclpy
   python3 app.py
   ```

2. **Setup Frontend:**
   ```bash
   cd ~/ros_workspace/src/warehouse_hmi/frontend
   npm install
   npm start
   ```

3. **Test with Live System:**
   ```bash
   # Terminal 1: Launch robot mission
   ros2 launch warehouse_robot_bringup warehouse_mission.launch.py
   
   # Terminal 2: Run HMI backend
   cd ~/ros_workspace/src/warehouse_hmi/backend
   python3 app.py
   
   # Terminal 3: Access dashboard
   # Open browser: http://localhost:5000
   ```

4. **Test Topics Manually:**
   ```bash
   # Publish test data
   ros2 topic pub /mission/status warehouse_msgs/msg/MissionStatus \
     "{mission_active: true, current_waypoint: 3, progress_percent: 30.0}"
   
   # Monitor backend receiving data
   ros2 topic echo /mission/status
   ```

---

## Notes

- **No code files included** - Only package structure and documentation
- Backend implementation is **not part of this repository**
- Use `HMI_BACKEND_TOPICS.md` as specification document
- Message definitions are in `warehouse_msgs` package
- Frontend assets (HTML/CSS/JS) should be placed in `frontend/` subdirectory

---

## Competition Requirements

- **Real-time updates** (<100ms latency for critical topics)
- **Reliable WebSocket** connection (auto-reconnect on failure)
- **Mobile-responsive** design (tablet/laptop display)
- **Clear visual alerts** for errors and warnings
- **Mission recording** capability (log all events)

---

For complete backend specification, see:  
**`docs/HMI_BACKEND_TOPICS.md`**
