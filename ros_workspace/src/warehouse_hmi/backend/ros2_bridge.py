#!/usr/bin/env python3
"""
ROS 2 Bridge Server for Warehouse HMI
Subscribes to ROS 2 topics and forwards data to web frontend via WebSocket
"""

import rclpy
from rclpy.node import Node
from rclpy.qos import QoSProfile, ReliabilityPolicy, HistoryPolicy
import json
import asyncio
from aiohttp import web
import aiohttp_cors
import socketio
from threading import Thread
import traceback

# ROS 2 Message Imports
from std_msgs.msg import String, Float32, Bool
from geometry_msgs.msg import Twist
from nav_msgs.msg import Path, Odometry, OccupancyGrid
from sensor_msgs.msg import LaserScan, Image
from diagnostic_msgs.msg import DiagnosticArray
from tf2_msgs.msg import TFMessage

# Custom message imports (assuming warehouse_msgs package)
try:
    from warehouse_msgs.msg import QRDetection, MissionStatus, WaypointStatus
except ImportError:
    print("WARNING: warehouse_msgs not found. Using placeholders.")
    QRDetection = None
    MissionStatus = None
    WaypointStatus = None


class ROS2WebBridge(Node):
    """
    Bridge between ROS 2 topics and web frontend
    Subscribes to all competition topics and broadcasts to WebSocket clients
    """
    
    def __init__(self, socketio_server):
        super().__init__('ros2_web_bridge')
        self.sio = socketio_server
        
        # QoS Profiles
        self.sensor_qos = QoSProfile(
            reliability=ReliabilityPolicy.BEST_EFFORT,
            history=HistoryPolicy.KEEP_LAST,
            depth=10
        )
        
        self.reliable_qos = QoSProfile(
            reliability=ReliabilityPolicy.RELIABLE,
            history=HistoryPolicy.KEEP_LAST,
            depth=10
        )
        
        # Latest data cache for new clients
        self.latest_data = {}
        
        self._create_subscriptions()
        self._create_publishers()
        
        self.get_logger().info('ROS 2 Web Bridge initialized')
    
    def _create_subscriptions(self):
        """Create all topic subscriptions"""
        try:
            # Mission Status (1 Hz)
            if MissionStatus:
                self.create_subscription(
                    MissionStatus,
                    '/mission/status',
                    lambda msg: self._forward_to_web('mission_status', self._mission_status_to_dict(msg)),
                    self.reliable_qos
                )
            
            # Waypoint Status (5 Hz)
            if WaypointStatus:
                self.create_subscription(
                    WaypointStatus,
                    '/waypoint/status',
                    lambda msg: self._forward_to_web('waypoint_status', self._waypoint_status_to_dict(msg)),
                    self.reliable_qos
                )
            
            # QR Detections (variable)
            if QRDetection:
                self.create_subscription(
                    QRDetection,
                    '/qr_detections',
                    lambda msg: self._forward_to_web('qr_detection', self._qr_detection_to_dict(msg)),
                    self.reliable_qos
                )
            
            # Navigation - Velocity Commands (20 Hz)
            self.create_subscription(
                Twist,
                '/cmd_vel',
                lambda msg: self._forward_to_web('cmd_vel', {
                    'linear': {'x': msg.linear.x, 'y': msg.linear.y, 'z': msg.linear.z},
                    'angular': {'x': msg.angular.x, 'y': msg.angular.y, 'z': msg.angular.z}
                }),
                self.reliable_qos
            )
            
            # Navigation - Path Plan (variable)
            self.create_subscription(
                Path,
                '/plan',
                lambda msg: self._forward_to_web('path_plan', self._path_to_dict(msg)),
                self.reliable_qos
            )
            
            # Odometry (20-50 Hz) - throttled to 5 Hz for web
            self.odom_counter = 0
            self.create_subscription(
                Odometry,
                '/odom',
                self._odom_callback,
                self.sensor_qos
            )
            
            # LiDAR Scan (10 Hz) - send statistics only
            self.create_subscription(
                LaserScan,
                '/scan',
                lambda msg: self._forward_to_web('lidar_scan', self._scan_stats(msg)),
                self.sensor_qos
            )
            
            # Emergency Stop (50 Hz)
            self.create_subscription(
                Bool,
                '/emergency_stop/status',
                lambda msg: self._forward_to_web('emergency_stop', {'active': msg.data}),
                self.reliable_qos
            )
            
            # Diagnostics (1 Hz)
            self.create_subscription(
                DiagnosticArray,
                '/diagnostics',
                lambda msg: self._forward_to_web('diagnostics', self._diagnostics_to_dict(msg)),
                self.reliable_qos
            )
            
            # Vertical Scanner Status
            self.create_subscription(
                String,
                '/vertical_scanner/status',
                lambda msg: self._forward_to_web('scanner_status', json.loads(msg.data)),
                self.reliable_qos
            )
            
            # Slider Height Feedback (10 Hz)
            self.create_subscription(
                Float32,
                '/slider/height_feedback',
                lambda msg: self._forward_to_web('slider_height', {'height_cm': msg.data}),
                self.reliable_qos
            )
            
            # Checkpoint Save Events
            self.create_subscription(
                String,
                '/checkpoint/saved',
                lambda msg: self._forward_to_web('checkpoint_saved', json.loads(msg.data)),
                self.reliable_qos
            )
            
            # Map (1 Hz) - send metadata only, not full occupancy grid
            self.create_subscription(
                OccupancyGrid,
                '/map',
                lambda msg: self._forward_to_web('map_info', {
                    'width': msg.info.width,
                    'height': msg.info.height,
                    'resolution': msg.info.resolution,
                    'origin': {
                        'x': msg.info.origin.position.x,
                        'y': msg.info.origin.position.y,
                        'z': msg.info.origin.position.z
                    }
                }),
                self.reliable_qos
            )
            
            self.get_logger().info('All topic subscriptions created')
            
        except Exception as e:
            self.get_logger().error(f'Error creating subscriptions: {str(e)}')
            traceback.print_exc()
    
    def _create_publishers(self):
        """Create publishers for control commands from web"""
        self.mission_start_pub = self.create_publisher(Bool, '/mission/start', 10)
        self.mission_abort_pub = self.create_publisher(Bool, '/mission/abort', 10)
        self.mission_pause_pub = self.create_publisher(Bool, '/mission/pause', 10)
        self.software_estop_pub = self.create_publisher(Bool, '/software_estop', 10)
        
        self.get_logger().info('Control publishers created')
    
    def _odom_callback(self, msg):
        """Throttle odometry to 5 Hz for web display"""
        self.odom_counter += 1
        if self.odom_counter % 4 == 0:  # 20 Hz / 4 = 5 Hz
            self._forward_to_web('odometry', {
                'position': {
                    'x': msg.pose.pose.position.x,
                    'y': msg.pose.pose.position.y,
                    'z': msg.pose.pose.position.z
                },
                'orientation': {
                    'x': msg.pose.pose.orientation.x,
                    'y': msg.pose.pose.orientation.y,
                    'z': msg.pose.pose.orientation.z,
                    'w': msg.pose.pose.orientation.w
                },
                'linear_velocity': {
                    'x': msg.twist.twist.linear.x,
                    'y': msg.twist.twist.linear.y
                },
                'angular_velocity': msg.twist.twist.angular.z
            })
    
    def _forward_to_web(self, event_name, data):
        """Forward ROS data to all WebSocket clients"""
        try:
            # Cache latest data
            self.latest_data[event_name] = data
            
            # Broadcast to all connected clients
            asyncio.run_coroutine_threadsafe(
                self.sio.emit(event_name, data),
                self.sio.async_handlers[0]  # Main event loop
            )
        except Exception as e:
            self.get_logger().error(f'Error forwarding {event_name}: {str(e)}')
    
    # Message conversion methods
    def _mission_status_to_dict(self, msg):
        """Convert MissionStatus message to dict"""
        return {
            'mission_active': msg.mission_active,
            'progress_percent': msg.progress_percent,
            'elapsed_seconds': msg.elapsed_seconds,
            'racks_completed': msg.racks_completed,
            'total_qr_detected': msg.total_qr_detected,
            'mission_state': msg.mission_state
        }
    
    def _waypoint_status_to_dict(self, msg):
        """Convert WaypointStatus message to dict"""
        return {
            'waypoint_id': msg.waypoint_id,
            'waypoint_name': msg.waypoint_name,
            'status': msg.status,
            'distance_to_target': msg.distance_to_target,
            'position_error': msg.position_error,
            'orientation_error': msg.orientation_error,
            'retry_count': msg.retry_count
        }
    
    def _qr_detection_to_dict(self, msg):
        """Convert QRDetection message to dict"""
        return {
            'rack_id': msg.rack_id,
            'shelf_id': msg.shelf_id,
            'item_code': msg.item_code,
            'height_cm': msg.height_cm,
            'position': {
                'x': msg.pose.position.x,
                'y': msg.pose.position.y,
                'z': msg.pose.position.z
            },
            'timestamp': msg.timestamp.sec + msg.timestamp.nanosec * 1e-9
        }
    
    def _path_to_dict(self, msg):
        """Convert Path message to dict (send only waypoints, not full path)"""
        return {
            'frame_id': msg.header.frame_id,
            'num_poses': len(msg.poses),
            'start': {
                'x': msg.poses[0].pose.position.x if msg.poses else 0,
                'y': msg.poses[0].pose.position.y if msg.poses else 0
            } if msg.poses else None,
            'goal': {
                'x': msg.poses[-1].pose.position.x if msg.poses else 0,
                'y': msg.poses[-1].pose.position.y if msg.poses else 0
            } if msg.poses else None
        }
    
    def _scan_stats(self, msg):
        """Extract LiDAR scan statistics"""
        ranges = [r for r in msg.ranges if msg.range_min < r < msg.range_max]
        return {
            'min_range': min(ranges) if ranges else 0,
            'max_range': max(ranges) if ranges else 0,
            'num_points': len(ranges),
            'angle_min': msg.angle_min,
            'angle_max': msg.angle_max
        }
    
    def _diagnostics_to_dict(self, msg):
        """Convert DiagnosticArray to dict"""
        return {
            'timestamp': msg.header.stamp.sec + msg.header.stamp.nanosec * 1e-9,
            'statuses': [
                {
                    'name': status.name,
                    'level': status.level,  # 0=OK, 1=WARN, 2=ERROR
                    'message': status.message,
                    'hardware_id': status.hardware_id
                }
                for status in msg.status
            ]
        }
    
    def publish_mission_start(self):
        """Publish mission start command"""
        msg = Bool()
        msg.data = True
        self.mission_start_pub.publish(msg)
        self.get_logger().info('Mission start command published')
    
    def publish_mission_abort(self):
        """Publish mission abort command"""
        msg = Bool()
        msg.data = True
        self.mission_abort_pub.publish(msg)
        self.get_logger().info('Mission abort command published')
    
    def publish_software_estop(self, active):
        """Publish software e-stop command"""
        msg = Bool()
        msg.data = active
        self.software_estop_pub.publish(msg)
        self.get_logger().info(f'Software E-Stop: {active}')


class WebServer:
    """
    WebSocket server for frontend communication
    """
    
    def __init__(self, ros_bridge):
        self.ros_bridge = ros_bridge
        self.sio = socketio.AsyncServer(
            async_mode='aiohttp',
            cors_allowed_origins='*',
            logger=True,
            engineio_logger=True
        )
        self.app = web.Application()
        self.sio.attach(self.app)
        
        self._register_socket_events()
        self._setup_cors()
    
    def _setup_cors(self):
        """Setup CORS for HTTP endpoints"""
        cors = aiohttp_cors.setup(self.app, defaults={
            "*": aiohttp_cors.ResourceOptions(
                allow_credentials=True,
                expose_headers="*",
                allow_headers="*"
            )
        })
        
        # Add HTTP health check endpoint
        resource = self.app.router.add_get('/health', self.health_check)
        cors.add(resource)
    
    async def health_check(self, request):
        """Health check endpoint"""
        return web.json_response({'status': 'ok', 'ros2_connected': True})
    
    def _register_socket_events(self):
        """Register WebSocket event handlers"""
        
        @self.sio.event
        async def connect(sid, environ):
            """Client connected"""
            print(f'Client connected: {sid}')
            # Send cached latest data to new client
            for event_name, data in self.ros_bridge.latest_data.items():
                await self.sio.emit(event_name, data, room=sid)
        
        @self.sio.event
        async def disconnect(sid):
            """Client disconnected"""
            print(f'Client disconnected: {sid}')
        
        @self.sio.event
        async def mission_start(sid):
            """Handle mission start command from web"""
            self.ros_bridge.publish_mission_start()
            await self.sio.emit('command_ack', {'command': 'mission_start', 'status': 'sent'})
        
        @self.sio.event
        async def mission_abort(sid):
            """Handle mission abort command from web"""
            self.ros_bridge.publish_mission_abort()
            await self.sio.emit('command_ack', {'command': 'mission_abort', 'status': 'sent'})
        
        @self.sio.event
        async def software_estop(sid, data):
            """Handle software e-stop toggle from web"""
            active = data.get('active', True)
            self.ros_bridge.publish_software_estop(active)
            await self.sio.emit('command_ack', {
                'command': 'software_estop',
                'status': 'sent',
                'active': active
            })
    
    async def start(self, host='0.0.0.0', port=3001):
        """Start the web server"""
        runner = web.AppRunner(self.app)
        await runner.setup()
        site = web.TCPSite(runner, host, port)
        await site.start()
        print(f'WebSocket server started on http://{host}:{port}')


def main():
    """Main entry point"""
    # Initialize ROS 2
    rclpy.init()
    
    # Create SocketIO server instance
    sio_server = socketio.AsyncServer(async_mode='aiohttp', cors_allowed_origins='*')
    
    # Create ROS 2 bridge node
    ros_bridge = ROS2WebBridge(sio_server)
    
    # Create web server
    web_server = WebServer(ros_bridge)
    web_server.sio = sio_server  # Use the same instance
    
    # Start web server in separate thread
    loop = asyncio.new_event_loop()
    
    def run_web_server():
        asyncio.set_event_loop(loop)
        loop.run_until_complete(web_server.start())
        loop.run_forever()
    
    web_thread = Thread(target=run_web_server, daemon=True)
    web_thread.start()
    
    # Run ROS 2 spin in main thread
    try:
        rclpy.spin(ros_bridge)
    except KeyboardInterrupt:
        pass
    finally:
        ros_bridge.destroy_node()
        rclpy.shutdown()
        loop.stop()


if __name__ == '__main__':
    main()
