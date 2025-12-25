# Breaking Changes: ROS2 Foxy to Humble
## Complete API Change Reference with Code Examples

This document provides detailed before/after code examples for all breaking changes between ROS2 Foxy and Humble that might affect your workspace.

---

## Table of Contents

1. [tf2_ros TransformListener Changes](#1-tf2_ros-transformlistener-changes)
2. [CMake Version Requirements](#2-cmake-version-requirements)
3. [Nav2 API Changes](#3-nav2-api-changes)
4. [rclcpp Future and Promise Changes](#4-rclcpp-future-and-promise-changes)
5. [Parameter API Changes](#5-parameter-api-changes)
6. [Launch File API Updates](#6-launch-file-api-updates)
7. [Lifecycle Node Changes](#7-lifecycle-node-changes)
8. [QoS Profile Updates](#8-qos-profile-updates)

---

## 1. tf2_ros TransformListener Changes

### ⚠️ BREAKING CHANGE: No Auto-Spin

**Impact:** HIGH for nodes using TF transforms  
**Status in your workspace:** ✅ Already handled correctly

### What Changed

In Foxy, `TransformListener` automatically created a thread to spin callbacks. In Humble, this was removed for better performance and explicit control.

### Before (Foxy)

```python
import rclpy
from rclpy.node import Node
from tf2_ros import Buffer, TransformListener

class MyNode(Node):
    def __init__(self):
        super().__init__('my_node')
        
        # In Foxy, this automatically spins TF callbacks
        self.tf_buffer = Buffer()
        self.tf_listener = TransformListener(self.tf_buffer, self)
        
        # This worked in Foxy
        transform = self.tf_buffer.lookup_transform('map', 'base_link', rclpy.time.Time())
```

### After (Humble)

**Option 1: Manual spin_once (Recommended for control)**

```python
import rclpy
from rclpy.node import Node
from tf2_ros import Buffer, TransformListener

class MyNode(Node):
    def __init__(self):
        super().__init__('my_node')
        
        # Humble: No automatic spinning
        self.tf_buffer = Buffer()
        self.tf_listener = TransformListener(self.tf_buffer, self)
        
    def run(self):
        while rclpy.ok():
            # Must explicitly spin to process TF callbacks
            rclpy.spin_once(self, timeout_sec=0.01)
            
            try:
                transform = self.tf_buffer.lookup_transform(
                    'map', 'base_link', rclpy.time.Time()
                )
                # Use transform...
            except Exception as e:
                pass

def main():
    rclpy.init()
    node = MyNode()
    node.run()
    rclpy.shutdown()
```

**Option 2: MultiThreadedExecutor**

```python
import rclpy
from rclpy.node import Node
from rclpy.executors import MultiThreadedExecutor
from tf2_ros import Buffer, TransformListener

class MyNode(Node):
    def __init__(self):
        super().__init__('my_node')
        
        self.tf_buffer = Buffer()
        self.tf_listener = TransformListener(self.tf_buffer, self)
        
        # Create timer to use transforms
        self.timer = self.create_timer(0.1, self.timer_callback)
    
    def timer_callback(self):
        try:
            transform = self.tf_buffer.lookup_transform(
                'map', 'base_link', rclpy.time.Time()
            )
            # Use transform...
        except Exception as e:
            pass

def main():
    rclpy.init()
    node = MyNode()
    
    # Use MultiThreadedExecutor to handle TF callbacks
    executor = MultiThreadedExecutor()
    executor.add_node(node)
    executor.spin()
    
    rclpy.shutdown()
```

### Your Code Status

**File:** `src/scuttle_navigation2/launch/geotag_recorder.py`

✅ **Already compatible!** Your code uses `spin_once()` in the main loop:

```python
# Line 249 in geotag_recorder.py
while rclpy.ok():
    # Process ROS callbacks (includes TF updates)
    rclpy.spin_once(self, timeout_sec=0.01)
```

**No changes needed.**

---

## 2. CMake Version Requirements

### ⚠️ REQUIRED: Update CMake Minimum Version

**Impact:** MEDIUM - Build warnings/errors  
**Status in your workspace:** ⚠️ Needs update

### What Changed

Ubuntu 22.04 ships with CMake 3.22.1. Using older versions can cause compatibility warnings.

### Before (Foxy)

```cmake
cmake_minimum_required(VERSION 3.5)
project(my_package)

find_package(ament_cmake REQUIRED)
# ... rest of CMakeLists.txt
```

### After (Humble)

```cmake
cmake_minimum_required(VERSION 3.22)
project(my_package)

find_package(ament_cmake REQUIRED)
# ... rest of CMakeLists.txt
```

### Your Files Requiring Update

1. `src/scuttle_bringup_ros2/CMakeLists.txt`
2. `src/scuttle_description_ros2/CMakeLists.txt`
3. `src/scuttle_gazebo_ros2/CMakeLists.txt`
4. `src/scuttle_navigation2/CMakeLists.txt`

**Fix:** Run the migration script or manually update:

```bash
find ~/eternal_ws/src -name "CMakeLists.txt" -exec sed -i 's/cmake_minimum_required(VERSION 3.5)/cmake_minimum_required(VERSION 3.22)/g' {} \;
```

---

## 3. Nav2 API Changes

### 🟡 MINOR: Package Renaming

**Impact:** LOW - Compatibility aliases exist  
**Status in your workspace:** ✅ Works with warnings

### What Changed

Several Nav2 packages were renamed for clarity in Humble.

### Package Name Changes

| Foxy Name | Humble Name | Status |
|-----------|-------------|--------|
| `nav2_recoveries` | `nav2_behaviors` | Alias exists |
| `recoveries_server` | `behavior_server` | Both work |

### Before (Foxy)

```yaml
# nav2_params.yaml
recoveries_server:
  ros__parameters:
    costmap_topic: local_costmap/costmap_raw
    footprint_topic: local_costmap/published_footprint
    cycle_frequency: 10.0
    recovery_plugins: ["spin", "backup", "wait"]
    spin:
      plugin: "nav2_recoveries/Spin"
    backup:
      plugin: "nav2_recoveries/BackUp"
    wait:
      plugin: "nav2_recoveries/Wait"
```

### After (Humble - Recommended)

```yaml
# nav2_params.yaml
behavior_server:
  ros__parameters:
    costmap_topic: local_costmap/costmap_raw
    footprint_topic: local_costmap/published_footprint
    cycle_frequency: 10.0
    behavior_plugins: ["spin", "backup", "wait"]
    spin:
      plugin: "nav2_behaviors/Spin"
    backup:
      plugin: "nav2_behaviors/BackUp"
    wait:
      plugin: "nav2_behaviors/Wait"
```

### Your Config Status

**File:** `src/scuttle_navigation2/config/nav2_params.yaml`

✅ **Current config works** but will show deprecation warnings.

**Optional update:** Change `recoveries_server` → `behavior_server` and `recovery_plugins` → `behavior_plugins`

---

## 4. rclcpp Future and Promise Changes

### 🔵 INFO: No Impact (No C++ Code)

**Impact:** NONE for your workspace  
**Status:** N/A - Your workspace has no C++ nodes

### What Changed (For Reference)

Future handling in `rclcpp` was updated for better exception handling.

### Before (Foxy - C++)

```cpp
#include <rclcpp/rclcpp.hpp>

auto future = client->async_send_request(request);

// Foxy: Blocking wait
if (rclcpp::spin_until_future_complete(node, future) == 
    rclcpp::FutureReturnCode::SUCCESS)
{
    auto response = future.get();
    // Use response...
}
```

### After (Humble - C++)

```cpp
#include <rclcpp/rclcpp.hpp>

auto future = client->async_send_request(request);

// Humble: Better timeout handling
auto status = rclcpp::spin_until_future_complete(
    node, future, std::chrono::seconds(1)
);

if (status == rclcpp::FutureReturnCode::SUCCESS) {
    auto response = future.get();
    // Use response...
} else {
    RCLCPP_ERROR(node->get_logger(), "Service call timeout");
}
```

**Not applicable to your workspace** (Python only).

---

## 5. Parameter API Changes

### 🔵 INFO: Minor Improvements

**Impact:** NONE for your code  
**Status:** ✅ Your code uses compatible patterns

### What Changed

Parameter declaration APIs were enhanced, but existing patterns still work.

### Before (Foxy)

```python
class MyNode(Node):
    def __init__(self):
        super().__init__('my_node')
        
        # Foxy style
        self.declare_parameter('my_param', 'default_value')
        param_value = self.get_parameter('my_param').value
```

### After (Humble - Enhanced)

```python
class MyNode(Node):
    def __init__(self):
        super().__init__('my_node')
        
        # Humble: Enhanced with descriptors
        from rcl_interfaces.msg import ParameterDescriptor
        
        descriptor = ParameterDescriptor(
            description='My parameter description',
            read_only=False
        )
        
        self.declare_parameter('my_param', 'default_value', descriptor)
        param_value = self.get_parameter('my_param').value
```

**Your code is compatible** - No changes needed.

---

## 6. Launch File API Updates

### ✅ GOOD NEWS: No Breaking Changes for Your Code

**Impact:** NONE  
**Status:** ✅ All your launch files are compatible

### What Stayed the Same

All your launch file patterns work in Humble:

```python
# All these patterns work in both Foxy and Humble
from ament_index_python.packages import get_package_share_directory
from launch import LaunchDescription
from launch.actions import DeclareLaunchArgument, IncludeLaunchDescription
from launch.actions import SetEnvironmentVariable
from launch.substitutions import LaunchConfiguration
from launch_ros.actions import Node
from nav2_common.launch import RewrittenYaml

# Node creation
Node(
    package='nav2_controller',
    executable='controller_server',
    output='screen',
    parameters=[configured_params],
    remappings=remappings
)

# Launch arguments
DeclareLaunchArgument(
    'use_sim_time', 
    default_value='true',
    description='Use simulation clock'
)
```

### New Features in Humble (Optional)

Humble added some new launch features you can optionally adopt:

```python
# New in Humble: GroupAction for better organization
from launch.actions import GroupAction

# Group related nodes
navigation_group = GroupAction([
    Node(package='nav2_controller', ...),
    Node(package='nav2_planner', ...),
    Node(package='nav2_bt_navigator', ...),
])
```

**Your launch files need no changes.**

---

## 7. Lifecycle Node Changes

### 🔵 INFO: No Impact (Not Used in Your Workspace)

**Impact:** NONE  
**Status:** N/A

Your workspace uses managed nodes through `lifecycle_manager`, not custom lifecycle nodes, so no changes needed.

---

## 8. QoS Profile Updates

### ✅ COMPATIBLE: No Changes Needed

**Impact:** NONE  
**Status:** ✅ Your code uses default QoS (works in both versions)

### What's Available

Humble added more predefined QoS profiles, but existing profiles work fine:

```python
from rclpy.qos import QoSProfile, QoSReliabilityPolicy, QoSHistoryPolicy

# Both Foxy and Humble
qos = QoSProfile(
    reliability=QoSReliabilityPolicy.RELIABLE,
    history=QoSHistoryPolicy.KEEP_LAST,
    depth=10
)

# Humble adds convenience profiles (optional to use)
from rclpy.qos import qos_profile_sensor_data
from rclpy.qos import qos_profile_system_default
```

**Your subscriptions/publishers use defaults** - No changes needed.

---

## Summary: What You Actually Need to Change

### ✅ Changes Handled by Migration Script

1. **CMake Version:** 3.5 → 3.22 (4 files)
2. **Nav2 Paths:** `/opt/ros/foxy/` → `/opt/ros/humble/` (1 file)

### ✅ Already Compatible (No Changes)

1. **tf2_ros usage:** Your code already uses `spin_once()`
2. **Launch files:** All compatible APIs
3. **Python nodes:** No breaking API changes
4. **Package.xml:** Already format="3"
5. **Gazebo plugins:** All compatible
6. **QoS profiles:** Using defaults (compatible)

### 🟡 Optional Improvements

1. **Nav2 config:** Update `recoveries_server` → `behavior_server` (removes deprecation warnings)
2. **Behavior trees:** Consider using Humble's enhanced default trees
3. **New Nav2 features:** Add smoother plugin, velocity smoother, etc.

---

## Migration Checklist

Use this checklist to verify your migration:

### Pre-Migration
- [ ] Ubuntu 22.04 installed
- [ ] ROS2 Humble installed
- [ ] Workspace backed up
- [ ] Current Foxy setup tested and working

### Migration Steps
- [ ] Clean build artifacts (`rm -rf build/ install/ log/`)
- [ ] Update CMakeLists.txt (cmake version 3.22)
- [ ] Update nav2_params.yaml (foxy → humble paths)
- [ ] Install Humble dependencies (`rosdep install`)
- [ ] Build workspace (`colcon build`)
- [ ] Source environment (`source install/setup.bash`)

### Post-Migration Verification
- [ ] All 4 packages appear in `ros2 pkg list`
- [ ] Gazebo launches successfully
- [ ] Robot model loads in simulation
- [ ] TF tree is complete (check with `view_frames`)
- [ ] LIDAR publishes on `/scan`
- [ ] Navigation stack starts without errors
- [ ] Can set navigation goals
- [ ] SLAM creates maps
- [ ] No unexpected warnings in logs

---

## Troubleshooting Common Issues

### Issue: "Could not find a package configuration file provided by..."

**Solution:**
```bash
# Missing dependencies
rosdep install --from-paths src --ignore-src -r -y
```

### Issue: CMake warnings about policy CMP0148

**Solution:**
Already handled - CMake 3.22 minimum version.

### Issue: TF lookups timeout

**Solution:**
Your code already handles this with timeout and spin_once.

### Issue: Nav2 deprecation warnings

**Solution:**
Optional - update `recoveries_server` → `behavior_server` in nav2_params.yaml.

### Issue: Gazebo crashes on startup

**Solution:**
```bash
# Download Gazebo models
mkdir -p ~/.gazebo/models
gazebo --verbose  # Let it download models
```

---

## References

- [ROS2 Humble Release Notes](https://docs.ros.org/en/humble/Releases/Release-Humble-Hawksbill.html)
- [Nav2 Humble Migration Guide](https://navigation.ros.org/migration/Galactic.html)
- [tf2_ros API Documentation](https://docs.ros.org/en/humble/p/tf2_ros/)
- [ament_cmake Guidelines](https://docs.ros.org/en/humble/How-To-Guides/Ament-CMake-Documentation.html)

---

**Document Version:** 1.0  
**Last Updated:** December 2, 2025  
**Applies to:** eternal_ws workspace migration from Foxy to Humble
