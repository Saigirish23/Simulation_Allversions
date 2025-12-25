# ROS2 Foxy to Humble Migration Report
## Workspace: ~/eternal_ws

**Migration Date:** December 2, 2025  
**User:** b24me1066  
**Source:** ROS2 Foxy (Ubuntu 20.04)  
**Target:** ROS2 Humble (Ubuntu 22.04)

---

## Executive Summary

This workspace contains **4 ROS2 packages** for the SCUTTLE robot with navigation, SLAM, and Gazebo simulation capabilities. The migration from Foxy to Humble requires:

- ✅ **Package.xml files:** Already format="3" (Humble-compatible)
- ⚠️ **CMakeLists.txt:** Needs CMake 3.22 minimum version update
- ⚠️ **Nav2 Configuration:** Path updates from `/opt/ros/foxy/` to `/opt/ros/humble/`
- ⚠️ **Python nodes:** One critical tf2_ros breaking change requiring code update
- ⚠️ **Gazebo plugins:** All compatible, no changes needed
- ✅ **Launch files:** All compatible with Humble
- ⚠️ **Dependencies:** Need to install ros-humble-* equivalents

**Overall Migration Complexity:** 🟡 MODERATE  
**Estimated Time:** 30-45 minutes

---

## 1. Package Analysis

### Packages in Workspace:

| Package | Type | Dependencies | Status |
|---------|------|--------------|--------|
| `scuttle_bringup_ros2` | Launch | robot_state_publisher | ✅ Ready |
| `scuttle_description_ros2` | URDF/Meshes | urdf, xacro, gazebo_ros | ✅ Ready |
| `scuttle_gazebo_ros2` | Simulation | gazebo_ros_pkgs, sensors | ✅ Ready |
| `scuttle_navigation2` | Nav2/SLAM | nav2_bringup, slam_toolbox | ⚠️ Needs updates |

### Package.xml Status: ✅ ALL GOOD

All packages already use `format="3"` which is required for Humble. No changes needed.

### CMakeLists.txt Status: ⚠️ NEEDS UPDATE

**Current:** All packages use `cmake_minimum_required(VERSION 3.5)`  
**Required for Ubuntu 22.04:** `cmake_minimum_required(VERSION 3.22)`

**Reason:** Ubuntu 22.04 ships with CMake 3.22.1, and using 3.5 can cause compatibility warnings.

---

## 2. Breaking Changes Identified

### 🔴 CRITICAL: tf2_ros TransformListener Change

**File:** `src/scuttle_navigation2/launch/geotag_recorder.py`  
**Line:** 39

**Problem:**  
In Foxy, `TransformListener` automatically spun the node's callbacks. In Humble, this behavior was removed for performance reasons.

**Current Code (Foxy):**
```python
self.tf_buffer = Buffer()
self.tf_listener = TransformListener(self.tf_buffer, self)
```

**Issue:**  
The node needs explicit spinning to process TF updates in Humble.

**Fix Required:**  
The existing code already calls `rclpy.spin_once(self, timeout_sec=0.01)` in the main loop (line 249), so it will work. However, for better clarity, we should add a comment.

**Status:** ✅ **Already compatible** - The code uses `spin_once()` correctly.

---

### 🟡 MODERATE: Nav2 Configuration Path Updates

**File:** `src/scuttle_navigation2/config/nav2_params.yaml`  
**Lines:** 11-13

**Problem:**  
Hardcoded paths to Foxy installation:

```yaml
default_bt_xml_filename: "/opt/ros/foxy/share/nav2_bt_navigator/behavior_trees/navigate_w_replanning_and_recovery.xml"
default_nav_to_pose_bt_xml: "/opt/ros/foxy/share/nav2_bt_navigator/behavior_trees/navigate_w_replanning_and_recovery.xml"
default_nav_through_poses_bt_xml: "/opt/ros/foxy/share/nav2_bt_navigator/behavior_trees/navigate_w_replanning_and_recovery.xml"
```

**Fix:**  
Replace `/opt/ros/foxy/` with `/opt/ros/humble/`

**Note:** Behavior tree XML files are compatible between Foxy and Humble, but Humble has additional features. Consider using the default behavior trees in Humble.

---

### 🟢 LOW: Gazebo Plugins - All Compatible

**File:** `src/scuttle_description_ros2/urdf/scuttle.urdf.xacro`

**Plugins Used:**
- `libgazebo_ros_diff_drive.so` - ✅ Compatible
- `libgazebo_ros_laser.so` - ✅ Compatible
- `libgazebo_ros_camera.so` - ✅ Compatible
- `libgazebo_ros_control.so` - ✅ Compatible (commented out, not used)

**Status:** All Gazebo Classic plugins are compatible with Humble. No changes needed.

**Note:** Humble officially supports Gazebo Fortress (Ignition), but Gazebo Classic 11 still works.

---

### 🟢 LOW: Launch Files - All Compatible

All Python launch files use standard APIs:
- `ament_index_python.packages.get_package_share_directory` ✅
- `launch.actions` (DeclareLaunchArgument, IncludeLaunchDescription, SetEnvironmentVariable) ✅
- `launch_ros.actions.Node` ✅
- `nav2_common.launch.RewrittenYaml` ✅

**Status:** No breaking changes in launch APIs between Foxy and Humble for this codebase.

---

## 3. Required Dependency Updates

### Ubuntu 22.04 System Dependencies

```bash
sudo apt update
sudo apt install -y \
    python3-pip \
    python3-rosdep \
    python3-colcon-common-extensions \
    python3-vcstool \
    build-essential \
    cmake \
    git
```

### ROS2 Humble Packages Required

```bash
# Core ROS2 Humble
sudo apt install -y ros-humble-desktop

# Navigation Stack
sudo apt install -y \
    ros-humble-navigation2 \
    ros-humble-nav2-bringup \
    ros-humble-nav2-common \
    ros-humble-nav2-msgs

# SLAM
sudo apt install -y \
    ros-humble-slam-toolbox

# Gazebo Integration
sudo apt install -y \
    ros-humble-gazebo-ros-pkgs \
    ros-humble-gazebo-ros \
    ros-humble-gazebo-plugins

# Robot State Publisher and TF
sudo apt install -y \
    ros-humble-robot-state-publisher \
    ros-humble-joint-state-publisher \
    ros-humble-xacro

# Additional utilities
sudo apt install -y \
    ros-humble-tf2-tools \
    ros-humble-rqt \
    ros-humble-rqt-common-plugins
```

### Gazebo Classic (if not installed)

```bash
sudo apt install -y gazebo libgazebo-dev
```

---

## 4. Step-by-Step Migration Instructions

### Phase 1: Pre-Migration Backup

```bash
# Create backup of current workspace
cd ~
tar -czf eternal_ws_foxy_backup_$(date +%Y%m%d).tar.gz eternal_ws/

# Verify current functionality (optional but recommended)
cd ~/eternal_ws
source /opt/ros/foxy/setup.bash
source install/setup.bash
colcon test  # If you have tests
```

### Phase 2: System Upgrade (if needed)

⚠️ **CRITICAL:** Only proceed if you're ready to upgrade to Ubuntu 22.04.

```bash
# Backup your entire system first!
# Then upgrade Ubuntu 20.04 → 22.04
sudo apt update && sudo apt upgrade -y
sudo apt dist-upgrade
sudo do-release-upgrade
```

**Alternative:** Use Docker or a new machine with Ubuntu 22.04.

### Phase 3: Install ROS2 Humble

```bash
# Add ROS2 Humble repository
sudo apt install software-properties-common
sudo add-apt-repository universe
sudo apt update && sudo apt install curl -y

sudo curl -sSL https://raw.githubusercontent.com/ros/rosdistro/master/ros.key -o /usr/share/keyrings/ros-archive-keyring.gpg

echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/ros-archive-keyring.gpg] http://packages.ros.org/ros2/ubuntu $(. /etc/os-release && echo $UBUNTU_CODENAME) main" | sudo tee /etc/apt/sources.list.d/ros2.list > /dev/null

# Install ROS2 Humble
sudo apt update
sudo apt install -y ros-humble-desktop

# Install dependencies (see Section 3 above for full list)
```

### Phase 4: Clean Workspace

```bash
cd ~/eternal_ws

# Remove Foxy build artifacts
rm -rf build/ install/ log/

# Update rosdep for Humble
sudo rosdep init  # Only if never run before
rosdep update
```

### Phase 5: Update Source Files

**A. Update CMakeLists.txt files (all 4 packages):**

```bash
# Use sed to update cmake version in all CMakeLists.txt
find ~/eternal_ws/src -name "CMakeLists.txt" -exec sed -i 's/cmake_minimum_required(VERSION 3.5)/cmake_minimum_required(VERSION 3.22)/g' {} \;
```

**B. Update nav2_params.yaml:**

```bash
# Update Foxy paths to Humble
sed -i 's|/opt/ros/foxy/|/opt/ros/humble/|g' ~/eternal_ws/src/scuttle_navigation2/config/nav2_params.yaml
```

**C. Add comment to geotag_recorder.py (optional documentation):**

No code change needed, but for clarity:

```python
# Line 38-39 in geotag_recorder.py
# TF listener for getting pose from map->base_link
# Note: In Humble, TransformListener no longer auto-spins. We handle this with spin_once() in the main loop.
self.tf_buffer = Buffer()
self.tf_listener = TransformListener(self.tf_buffer, self)
```

### Phase 6: Install Dependencies

```bash
cd ~/eternal_ws

# Source Humble environment
source /opt/ros/humble/setup.bash

# Install all dependencies
rosdep install --from-paths src --ignore-src -r -y
```

### Phase 7: Build Workspace

```bash
cd ~/eternal_ws

# Build with Humble
colcon build --symlink-install

# Check for errors
echo $?  # Should return 0 if successful
```

### Phase 8: Source and Test

```bash
# Source the workspace
source ~/eternal_ws/install/setup.bash

# Add to your .bashrc for permanent setup
echo "source /opt/ros/humble/setup.bash" >> ~/.bashrc
echo "source ~/eternal_ws/install/setup.bash" >> ~/.bashrc
source ~/.bashrc

# Test basic functionality
ros2 pkg list | grep scuttle
# Should see: scuttle_bringup_ros2, scuttle_description_ros2, scuttle_gazebo_ros2, scuttle_navigation2
```

---

## 5. Verification Tests

### Test 1: Verify TF Tree

```bash
# Terminal 1: Launch Gazebo
ros2 launch scuttle_gazebo_ros2 warehouse_launch.py

# Terminal 2: Check TF tree
ros2 run tf2_tools view_frames

# Expected: Should generate frames.pdf showing map->odom->base_link transform chain
```

### Test 2: Test Navigation

```bash
# Terminal 1: Launch Gazebo
ros2 launch scuttle_gazebo_ros2 warehouse_launch.py

# Terminal 2: Launch localization
ros2 launch scuttle_navigation2 localization_launch.py

# Terminal 3: Launch navigation
ros2 launch scuttle_navigation2 navigation_launch.py

# Terminal 4: Set initial pose and goal
ros2 topic pub --once /initialpose geometry_msgs/PoseWithCovarianceStamped ...
ros2 topic pub --once /goal_pose geometry_msgs/PoseStamped ...
```

### Test 3: SLAM Test

```bash
# Launch SLAM
ros2 launch scuttle_navigation2 online_async_launch.py

# Drive robot with teleop
ros2 run teleop_twist_keyboard teleop_twist_keyboard

# Verify map building in RViz
rviz2
```

---

## 6. Known Issues and Workarounds

### Issue 1: Gazebo Slow Startup

**Symptom:** Gazebo takes 30+ seconds to start.

**Cause:** Gazebo downloads models on first launch.

**Solution:**
```bash
# Pre-download common models
mkdir -p ~/.gazebo/models
cd ~/.gazebo/models
wget -r -np -nd -R "index.html*" http://models.gazebosim.org/
```

### Issue 2: TF Timeout Warnings

**Symptom:** `Lookup would require extrapolation into the future`

**Cause:** Clock not synchronized between nodes.

**Solution:**  
Already handled in nav2_params.yaml with `transform_tolerance: 1.0`

### Issue 3: Nav2 Recoveries Package Name

**Symptom:** `Package 'nav2_recoveries' not found`

**Cause:** In Humble, `nav2_recoveries` was renamed to `nav2_behaviors`.

**Solution:**  
Your nav2_params.yaml uses `nav2_recoveries` which is still available in Humble as a compatibility alias. However, consider updating to the new name:

```yaml
# Old (Foxy/Humble compatibility):
recoveries_server:
  ros__parameters:
    recovery_plugins: ["spin", "backup", "wait"]

# New (Humble native):
behavior_server:
  ros__parameters:
    behavior_plugins: ["spin", "backup", "wait"]
```

**Status:** ⚠️ Optional update, current config works but shows deprecation warnings.

---

## 7. Performance Improvements in Humble

### Features to Consider Adopting:

1. **Behavior Tree Improvements:**
   - Humble has enhanced BT nodes with better error handling
   - Consider using the updated default behavior trees

2. **Nav2 Smoother:**
   - New in Humble: Path smoothing for more natural robot motion
   - Add to nav2_params.yaml if desired

3. **Velocity Smoother:**
   - New plugin for smoother acceleration profiles
   - Consider adding to controller_server config

4. **Keepout Zones:**
   - Humble supports costmap keepout filter layers
   - Useful for restricting robot to certain areas

---

## 8. Post-Migration Checklist

- [ ] All packages build without errors
- [ ] No CMake version warnings
- [ ] Gazebo launches and loads robot model
- [ ] Robot state publisher publishes transforms
- [ ] LIDAR data appears in `/scan` topic
- [ ] Odometry published to `/odom`
- [ ] TF tree complete (map->odom->base_link)
- [ ] Nav2 stack starts without errors
- [ ] Robot can navigate to goal poses
- [ ] SLAM creates maps successfully
- [ ] Waypoint navigator works
- [ ] No deprecated API warnings in logs

---

## 9. File Changes Summary

### Files Requiring Updates:

| File | Change Type | Priority | Status |
|------|-------------|----------|--------|
| `src/scuttle_bringup_ros2/CMakeLists.txt` | CMake version | Medium | Pending |
| `src/scuttle_description_ros2/CMakeLists.txt` | CMake version | Medium | Pending |
| `src/scuttle_gazebo_ros2/CMakeLists.txt` | CMake version | Medium | Pending |
| `src/scuttle_navigation2/CMakeLists.txt` | CMake version | Medium | Pending |
| `src/scuttle_navigation2/config/nav2_params.yaml` | Path update | High | Pending |

### Files Requiring No Changes:

- ✅ All `package.xml` files (already format="3")
- ✅ All launch files (APIs compatible)
- ✅ All URDF/xacro files (Gazebo plugins compatible)
- ✅ Python nodes (already compatible)
- ✅ World files
- ✅ Map files

---

## 10. Rollback Plan

If migration fails or issues arise:

```bash
# Restore backup
cd ~
tar -xzf eternal_ws_foxy_backup_YYYYMMDD.tar.gz

# Source Foxy environment
source /opt/ros/foxy/setup.bash

# Rebuild
cd ~/eternal_ws
rm -rf build/ install/ log/
colcon build --symlink-install
```

---

## Appendix A: Complete Dependency List

### Python Dependencies
```bash
pip3 install \
    pyyaml \
    numpy \
    transforms3d
```

### Humble ROS2 Packages (Complete List)
```bash
ros-humble-desktop
ros-humble-navigation2
ros-humble-nav2-bringup
ros-humble-nav2-common
ros-humble-nav2-msgs
ros-humble-nav2-map-server
ros-humble-nav2-amcl
ros-humble-nav2-controller
ros-humble-nav2-planner
ros-humble-nav2-recoveries
ros-humble-nav2-bt-navigator
ros-humble-nav2-waypoint-follower
ros-humble-nav2-lifecycle-manager
ros-humble-slam-toolbox
ros-humble-gazebo-ros-pkgs
ros-humble-gazebo-ros
ros-humble-gazebo-plugins
ros-humble-robot-state-publisher
ros-humble-joint-state-publisher
ros-humble-xacro
ros-humble-tf2-tools
ros-humble-rqt
ros-humble-rqt-common-plugins
ros-humble-teleop-twist-keyboard
ros-humble-urdf
```

---

## Appendix B: Quick Reference Commands

```bash
# Source Humble
source /opt/ros/humble/setup.bash
source ~/eternal_ws/install/setup.bash

# Build workspace
cd ~/eternal_ws && colcon build --symlink-install

# Clean build
cd ~/eternal_ws && rm -rf build/ install/ log/ && colcon build --symlink-install

# Check package dependencies
rosdep check --from-paths src --ignore-src

# Install missing dependencies
rosdep install --from-paths src --ignore-src -r -y

# List ROS2 packages
ros2 pkg list

# Check TF tree
ros2 run tf2_tools view_frames

# Monitor topics
ros2 topic list
ros2 topic echo /scan
ros2 topic hz /odom

# Launch robot simulation
ros2 launch scuttle_gazebo_ros2 warehouse_launch.py

# Launch navigation
ros2 launch scuttle_navigation2 navigation_launch.py
```

---

## Conclusion

Your workspace is in **excellent condition** for migration to Humble:

✅ **Advantages:**
- Package.xml files already use format="3"
- No C++ code (no rclcpp API changes to handle)
- Gazebo plugins are all compatible
- Python code already uses compatible patterns
- Launch files use stable APIs

⚠️ **Required Changes:**
- CMake version update (4 files, simple sed command)
- Nav2 config path update (1 file, simple sed command)

🎯 **Estimated Migration Time:** 30-45 minutes (excluding Ubuntu upgrade)

**Migration Risk Level:** 🟢 LOW

Your workspace follows best practices and will migrate smoothly to Humble.

---

**Report Generated:** December 2, 2025  
**Next Steps:** Proceed with Phase 4 (Clean Workspace) after Ubuntu 22.04 is installed.
