# Warehouse HMI Backend

## Purpose
ROS 2 to WebSocket bridge server that subscribes to all competition topics and forwards real-time data to the web frontend dashboard.

## Architecture

```
┌─────────────────┐         ┌─────────────────┐         ┌─────────────────┐
│   ROS 2 Topics  │ ──────> │  ros2_bridge.py │ ──────> │  Web Frontend   │
│  (Competition)  │         │   (This Server) │         │   (React/Vue)   │
└─────────────────┘         └─────────────────┘         └─────────────────┘
                                    │
                                    │ WebSocket
                                    │ Port 3001
                                    │
                            ┌───────┴────────┐
                            │  SocketIO      │
                            │  Broadcasting  │
                            └────────────────┘
```

## Features

### 1. **ROS 2 Topic Subscriptions**
Subscribes to 40+ competition topics:
- Mission status & waypoint tracking
- QR code detections
- Navigation data (velocity, path, odometry)
- Sensor data (LiDAR, camera)
- Safety systems (e-stop, diagnostics)
- Vertical scanner status
- Checkpoint events
- Map data

### 2. **WebSocket Broadcasting**
- Real-time data forwarding to all connected clients
- Automatic throttling of high-frequency topics
- Data caching for new client connections
- JSON serialization of ROS messages

### 3. **Control Commands**
Frontend can send control commands via WebSocket:
- `mission_start` - Start autonomous mission
- `mission_abort` - Emergency abort mission
- `software_estop` - Software emergency stop toggle

### 4. **Error Handling**
- Try-catch blocks for all message conversions
- Graceful handling of missing message types
- Connection resilience
- Logging for debugging

## Installation

### Prerequisites
```bash
# ROS 2 Humble must be installed and sourced
source /opt/ros/humble/setup.bash

# Build workspace to generate custom messages
cd ~/ros_workspace
colcon build --packages-select warehouse_msgs
source install/setup.bash
```

### Python Dependencies
```bash
cd ~/ros_workspace/src/warehouse_hmi/backend
pip3 install -r requirements.txt
```

Dependencies:
- `aiohttp>=3.9.0` - Async HTTP server
- `python-socketio>=5.10.0` - WebSocket communication
- `aiohttp-cors>=0.7.0` - CORS support

## Usage

### Start Backend Server
```bash
# Method 1: Direct execution
cd ~/ros_workspace/src/warehouse_hmi/backend
python3 ros2_bridge.py

# Method 2: Via ROS 2 run (after package installation)
ros2 run warehouse_hmi ros2_bridge.py
```

Server will start on `http://0.0.0.0:3001`

### Frontend Connection
```javascript
// React/Vue frontend example
import io from 'socket.io-client';

const socket = io('http://localhost:3001');

// Subscribe to mission status
socket.on('mission_status', (data) => {
  console.log('Mission progress:', data.progress_percent);
  console.log('Racks completed:', data.racks_completed);
});

// Subscribe to QR detections
socket.on('qr_detection', (data) => {
  console.log('QR detected:', data.item_code);
});

// Send mission start command
socket.emit('mission_start');
```

## WebSocket Events

### Incoming (ROS → Frontend)

| Event Name | Frequency | Data Structure |
|------------|-----------|----------------|
| `mission_status` | 1 Hz | `{mission_active, progress_percent, elapsed_seconds, ...}` |
| `waypoint_status` | 5 Hz | `{waypoint_id, status, distance_to_target, ...}` |
| `qr_detection` | Variable | `{rack_id, shelf_id, item_code, height_cm, ...}` |
| `cmd_vel` | 20 Hz | `{linear: {x, y, z}, angular: {x, y, z}}` |
| `odometry` | 5 Hz* | `{position: {x, y, z}, orientation: {...}, ...}` |
| `lidar_scan` | 10 Hz | `{min_range, max_range, num_points, ...}` |
| `emergency_stop` | 50 Hz | `{active: boolean}` |
| `diagnostics` | 1 Hz | `{timestamp, statuses: [...]}` |
| `scanner_status` | Variable | `{current_level, progress, ...}` |
| `slider_height` | 10 Hz | `{height_cm: float}` |
| `checkpoint_saved` | Event | `{waypoint_index, elapsed_time, ...}` |
| `map_info` | 1 Hz | `{width, height, resolution, origin}` |

*Throttled from 20-50 Hz source

### Outgoing (Frontend → ROS)

| Event Name | Description |
|------------|-------------|
| `mission_start` | Start autonomous mission |
| `mission_abort` | Emergency mission abort |
| `software_estop` | Toggle software e-stop `{active: boolean}` |

### Acknowledgments

| Event Name | Description |
|------------|-------------|
| `command_ack` | Command receipt confirmation |

## Message Conversions

The bridge converts ROS 2 messages to JSON-friendly dictionaries:

```python
# Example: MissionStatus message
{
  "mission_active": True,
  "progress_percent": 45.5,
  "elapsed_seconds": 543,
  "racks_completed": 4,
  "total_qr_detected": 18,
  "mission_state": "NAVIGATING"
}

# Example: QRDetection message
{
  "rack_id": "R02",
  "shelf_id": "S3",
  "item_code": "ITM7849",
  "height_cm": 120.5,
  "position": {"x": 2.5, "y": 1.3, "z": 1.2},
  "timestamp": 1733491234.567
}
```

## Performance Optimizations

1. **Throttling**: High-frequency topics (odometry 20-50 Hz) are throttled to 5 Hz for web display
2. **Summarization**: LiDAR scans send statistics instead of full range arrays
3. **Caching**: Latest data cached for instant delivery to new clients
4. **Selective Broadcasting**: Map sends metadata only, not full occupancy grid

## Testing

### Health Check
```bash
curl http://localhost:3001/health
# Response: {"status": "ok", "ros2_connected": true}
```

### WebSocket Test (Python)
```python
import socketio

sio = socketio.Client()

@sio.on('mission_status')
def on_mission_status(data):
    print(f"Mission: {data}")

sio.connect('http://localhost:3001')
sio.wait()
```

### ROS 2 Topic Monitor
```bash
# Verify ROS topics are publishing
ros2 topic echo /mission/status
ros2 topic echo /qr_detections
ros2 topic echo /cmd_vel
```

## Troubleshooting

### warehouse_msgs Import Error
```bash
# Rebuild custom messages
cd ~/ros_workspace
colcon build --packages-select warehouse_msgs
source install/setup.bash
```

### Port Already in Use
```bash
# Kill existing process on port 3001
sudo lsof -ti:3001 | xargs kill -9

# Or change port in ros2_bridge.py:
# await web_server.start(host='0.0.0.0', port=3002)
```

### WebSocket Connection Refused
- Check firewall: `sudo ufw allow 3001`
- Verify server is running: `curl http://localhost:3001/health`
- Check CORS settings if connecting from different origin

## Development

### Adding New Topics
1. Add subscription in `_create_subscriptions()`:
```python
self.create_subscription(
    MessageType,
    '/topic_name',
    lambda msg: self._forward_to_web('event_name', self._convert_msg(msg)),
    self.reliable_qos
)
```

2. Add message converter method:
```python
def _convert_msg(self, msg):
    return {
        'field1': msg.field1,
        'field2': msg.field2
    }
```

3. Update frontend to listen for new event:
```javascript
socket.on('event_name', (data) => {
  // Handle new data
});
```

## Integration with Frontend

The frontend (in `../frontend/`) expects this backend to be running on port 3001. Update `src/lib/api.ts` in frontend:

```typescript
export const WEBSOCKET_URL = 'http://localhost:3001';
export const socket = io(WEBSOCKET_URL);
```

## Production Deployment

### Systemd Service
```ini
# /etc/systemd/system/warehouse-hmi-backend.service
[Unit]
Description=Warehouse HMI ROS 2 Bridge
After=network.target

[Service]
Type=simple
User=YOUR_USERNAME
WorkingDirectory=/path/to/ros_workspace/src/warehouse_hmi/backend
Environment="PATH=/opt/ros/humble/bin:/usr/local/bin:/usr/bin:/bin"
ExecStart=/usr/bin/python3 /path/to/ros_workspace/src/warehouse_hmi/backend/ros2_bridge.py
Restart=on-failure

[Install]
WantedBy=multi-user.target
```

Enable and start:
```bash
sudo systemctl enable warehouse-hmi-backend
sudo systemctl start warehouse-hmi-backend
sudo systemctl status warehouse-hmi-backend
```

## License
Competition use only - See main workspace LICENSE

## References
- ROS 2 rclpy documentation: https://docs.ros.org/en/humble/p/rclpy/
- Socket.IO Python: https://python-socketio.readthedocs.io/
- aiohttp documentation: https://docs.aiohttp.org/
