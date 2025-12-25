#!/usr/bin/env python3
"""
Set initial pose for AMCL in MAP frame - Ultimate TF-safe version
Position: (3.1, -0.4) facing west

This version uses CURRENT time (not past) and relies on TF buffer's
extrapolation tolerance to handle minor timing differences.
"""
import rclpy
from rclpy.node import Node
from geometry_msgs.msg import PoseWithCovarianceStamped
from rclpy.time import Time
import math
import time as pytime

def quaternion_from_euler(roll, pitch, yaw):
    """Convert euler angles to quaternion"""
    cy = math.cos(yaw * 0.5)
    sy = math.sin(yaw * 0.5)
    cp = math.cos(pitch * 0.5)
    sp = math.sin(pitch * 0.5)
    cr = math.cos(roll * 0.5)
    sr = math.sin(roll * 0.5)
    
    w = cr * cp * cy + sr * sp * sy
    x = sr * cp * cy - cr * sp * sy
    y = cr * sp * cy + sr * cp * sy
    z = cr * cp * sy - sr * sp * cy
    
    return [x, y, z, w]

class InitialPoseSetter(Node):
    def __init__(self):
        super().__init__('initial_pose_publisher')
        
        # Create publisher
        self.pub = self.create_publisher(
            PoseWithCovarianceStamped, 
            '/initialpose', 
            10
        )
        
        # Robot spawn position
        self.spawn_x = 3.1
        self.spawn_y = -0.4
        self.spawn_yaw = 3.14159  # Facing west
        
    def publish_initial_pose(self):
        """Publish initial pose with CURRENT timestamp"""
        
        # Wait for system to stabilize and TF to be publishing
        self.get_logger().info("Waiting for TF system to stabilize...")
        pytime.sleep(5.0)  # Increased wait to ensure TF buffer is populated
        
        msg = PoseWithCovarianceStamped()
        msg.header.frame_id = 'map'
        
        # Position
        msg.pose.pose.position.x = self.spawn_x
        msg.pose.pose.position.y = self.spawn_y
        msg.pose.pose.position.z = 0.0
        
        # Orientation (facing west)
        quat = quaternion_from_euler(0, 0, self.spawn_yaw)
        msg.pose.pose.orientation.x = quat[0]
        msg.pose.pose.orientation.y = quat[1]
        msg.pose.pose.orientation.z = quat[2]
        msg.pose.pose.orientation.w = quat[3]
        
        # Covariance (initial uncertainty)
        msg.pose.covariance = [
            0.25, 0.0, 0.0, 0.0, 0.0, 0.0,
            0.0, 0.25, 0.0, 0.0, 0.0, 0.0,
            0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
            0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
            0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
            0.0, 0.0, 0.0, 0.0, 0.0, 0.06853892326654787
        ]
        
        self.get_logger().info("=" * 60)
        self.get_logger().info("Publishing Initial Pose:")
        self.get_logger().info(f"  Frame: {msg.header.frame_id}")
        self.get_logger().info(f"  Position: ({self.spawn_x:.2f}, {self.spawn_y:.2f})")
        self.get_logger().info(f"  Orientation: {self.spawn_yaw:.2f} rad (facing west)")
        self.get_logger().info("=" * 60)
        
        # Publish multiple times with CURRENT timestamp each time
        success_count = 0
        for i in range(10):
            # CRITICAL: Use CURRENT time, not past time
            # The TF buffer will handle small extrapolation automatically
            msg.header.stamp = self.get_clock().now().to_msg()
            
            self.pub.publish(msg)
            self.get_logger().info(f"Published #{i+1}/10 at time {msg.header.stamp.sec}.{msg.header.stamp.nanosec:09d}")
            pytime.sleep(0.3)
            success_count += 1
        
        self.get_logger().info("=" * 60)
        self.get_logger().info(f"✓ Published {success_count} initial pose messages")
        self.get_logger().info("Check AMCL terminal for 'Setting pose' messages")
        self.get_logger().info("Minor extrapolation warnings (<0.1s) are OK and won't affect navigation")
        self.get_logger().info("=" * 60)

def main():
    rclpy.init()
    node = InitialPoseSetter()
    
    try:
        node.publish_initial_pose()
        
        # Keep node alive briefly
        pytime.sleep(2.0)
        
    except KeyboardInterrupt:
        node.get_logger().info("Interrupted by user")
    finally:
        node.destroy_node()
        rclpy.shutdown()

if __name__ == '__main__':
    main()