# Empty World Navigation Testing Guide
**Date:** December 4, 2025  
**Purpose:** Test navigation stack in simple environment without obstacles

---

## 🚀 **COMPLETE LAUNCH SEQUENCE**

### **Terminal 1: Launch Empty World with Robot**
```bash
cd ~/eternal_ws && source install/setup.bash
ros2 launch scuttle_gazebo_ros2 empty_world_launch.py
```

**Expected:** Gazebo opens with robot in flat empty world

---

### **Terminal 2: Launch Robot State Publisher**
```bash
cd ~/eternal_ws && source install/setup.bash
ros2 launch scuttle_gazebo_ros2 robot_state_publisher.launch.py
```

**Expected:** Publishes robot URDF and TF transforms

---

### **Terminal 3: Launch RViz for Visualization**
```bash
cd ~/eternal_ws && source install/setup.bash
rviz2
```

**Manual RViz Setup:**
1. Set **Fixed Frame** to `odom`
2. Add displays:
   - **RobotModel** (topic: `/robot_description`)
   - **TF** (show all frames)
   - **LaserScan** (topic: `/scan`)
   - **Path** (topic: `/plan`)
   - **Path** (topic: `/local_plan`) - rename to "Local Plan"
3. Add tools:
   - **2D Nav Goal** (from toolbar)

---

### **Terminal 4: Test Teleoperation First**
```bash
cd ~/eternal_ws && source install/setup.bash
ros2 run teleop_twist_keyboard teleop_twist_keyboard --ros-args --remap cmd_vel:=/cmd_vel
```

**Test:** Drive robot with keyboard (i/j/k/l keys) to verify basic control works

---

### **Terminal 5: Launch Nav2 (No Map Mode)**
```bash
cd ~/eternal_ws && source install/setup.bash

# Create temporary params file for empty world
cat > /tmp/nav2_empty_world.yaml << 'EOF'
bt_navigator:
  ros__parameters:
    use_sim_time: True
    global_frame: odom
    robot_base_frame: base_link
    odom_topic: /odom

controller_server:
  ros__parameters:
    use_sim_time: True
    controller_frequency: 20.0
    min_x_velocity_threshold: 0.001
    min_theta_velocity_threshold: 0.001
    progress_checker_plugin: "progress_checker"
    goal_checker_plugins: ["general_goal_checker"]
    controller_plugins: ["FollowPath"]

    progress_checker:
      plugin: "nav2_controller::SimpleProgressChecker"
      required_movement_radius: 0.5
      movement_time_allowance: 10.0
    
    general_goal_checker:
      plugin: "nav2_controller::SimpleGoalChecker"
      xy_goal_tolerance: 0.15
      yaw_goal_tolerance: 0.20
    
    FollowPath:
      plugin: "dwb_core::DWBLocalPlanner"
      min_vel_x: 0.0
      max_vel_x: 0.1
      max_vel_theta: 0.2
      min_speed_xy: 0.0
      max_speed_xy: 0.1
      acc_lim_x: 0.5
      acc_lim_theta: 1.0
      decel_lim_x: -0.8
      decel_lim_theta: -1.5
      vx_samples: 8
      vtheta_samples: 15
      sim_time: 2.0
      linear_granularity: 0.05
      angular_granularity: 0.025
      xy_goal_tolerance: 0.15
      critics: ["RotateToGoal", "Oscillation", "BaseObstacle", "GoalAlign", "PathAlign", "PathDist", "GoalDist"]
      BaseObstacle.scale: 0.02
      PathAlign.scale: 32.0
      GoalAlign.scale: 24.0
      PathDist.scale: 32.0
      GoalDist.scale: 24.0

local_costmap:
  local_costmap:
    ros__parameters:
      update_frequency: 5.0
      publish_frequency: 2.0
      global_frame: odom
      robot_base_frame: base_link
      use_sim_time: True
      rolling_window: true
      width: 6
      height: 6
      resolution: 0.05
      footprint: "[[-0.30, -0.225], [-0.30, 0.225], [0.30, 0.225], [0.30, -0.225]]"
      plugins: ["obstacle_layer", "inflation_layer"]
      
      obstacle_layer:
        plugin: "nav2_costmap_2d::ObstacleLayer"
        enabled: True
        observation_sources: scan
        scan:
          topic: /scan
          max_obstacle_height: 0.5
          min_obstacle_height: 0.05
          clearing: True
          marking: True
          data_type: "LaserScan"
          obstacle_max_range: 5.0
          raytrace_max_range: 5.5
      
      inflation_layer:
        plugin: "nav2_costmap_2d::InflationLayer"
        inflation_radius: 0.20
        cost_scaling_factor: 3.0
      
      always_send_full_costmap: True

planner_server:
  ros__parameters:
    expected_planner_frequency: 2.0
    use_sim_time: True
    planner_plugins: ["GridBased"]
    GridBased:
      plugin: "nav2_smac_planner/SmacPlanner2D"
      tolerance: 0.5
      max_planning_time: 3.0
      allow_unknown: true

behavior_server:
  ros__parameters:
    use_sim_time: True
    global_frame: odom
    robot_base_frame: base_link
    transform_timeout: 0.1
    simulate_ahead_time: 2.0
EOF

# Launch Nav2 without map
ros2 launch nav2_bringup navigation_launch.py \
  use_sim_time:=True \
  params_file:=/tmp/nav2_empty_world.yaml
```

**Expected:** Nav2 stack starts in odometry-only mode (no global map)

---

## 🎯 **TESTING PROCEDURE**

### **Step 1: Verify Robot is Visible in RViz**
- You should see robot model in center
- TF frames showing (base_link, wheels, lidar, etc.)
- LaserScan showing in empty space (no obstacles)

### **Step 2: Send First Nav Goal**
1. In RViz toolbar, click **"2D Nav Goal"** button
2. Click 2 meters in front of robot
3. Drag to set orientation (arrow direction)
4. Release mouse

**Expected Behavior:**
- Blue/cyan local path appears immediately
- Robot starts moving forward at 0.1 m/s
- Path updates as robot moves
- Robot stops within ±15cm of goal

### **Step 3: Test Multiple Goals**
Send goals in different directions:
```
Goal 1: (2.0, 0.0)   - Forward
Goal 2: (2.0, 2.0)   - Diagonal right
Goal 3: (0.0, 2.0)   - Pure left
Goal 4: (-2.0, 0.0)  - Backward
Goal 5: (0.0, 0.0)   - Return to start
```

### **Step 4: Monitor Topics**
```bash
# In Terminal 6: Watch local plan
ros2 topic echo /local_plan

# Check velocity commands
ros2 topic echo /cmd_vel

# Check controller status
ros2 topic echo /controller_server/transition_event
```

---

## ✅ **SUCCESS CRITERIA**

- ✅ Robot moves smoothly at 0.1 m/s
- ✅ Path (blue line) visible in RViz
- ✅ Robot reaches goals within ±15cm
- ✅ No "failed to create plan" errors
- ✅ Clean deceleration and stopping

---

## 🔧 **TROUBLESHOOTING**

### **Issue: No path appears**
```bash
# Check if controller is running
ros2 node list | grep controller_server

# Check local_plan topic
ros2 topic hz /local_plan
```

### **Issue: Robot doesn't move**
```bash
# Check cmd_vel is being published
ros2 topic hz /cmd_vel

# Verify differential drive plugin is active
ros2 topic list | grep cmd_vel
```

### **Issue: "No costmap available"**
```bash
# Restart controller server
ros2 lifecycle set /controller_server configure
ros2 lifecycle set /controller_server activate
```

---

## 📊 **EXPECTED OUTPUT - Terminal 5 (Nav2)**

```
[controller_server]: Controller Server configured
[controller_server]: Controller Server activated
[planner_server]: Planner Server configured  
[planner_server]: Planner Server activated
[bt_navigator]: Behavior Tree Navigator ready
[controller_server]: Received goal (2.0, 0.0)
[controller_server]: Following path with X waypoints
[controller_server]: Goal reached!
```

---

## 🎯 **NEXT STEPS AFTER SUCCESS**

Once navigation works in empty world:
1. ✅ Test in `scuttle_empty_room.world` (flat room with walls)
2. ✅ Test in `scuttle_room_with_walls_1.world` (simple obstacles)
3. ✅ Finally test in `warehouse.world` (full competition environment)

---

## 🚀 **QUICK START (All-in-One)**

```bash
# Terminal 1
cd ~/eternal_ws && source install/setup.bash && ros2 launch scuttle_gazebo_ros2 empty_world_launch.py

# Terminal 2  
cd ~/eternal_ws && source install/setup.bash && ros2 launch scuttle_gazebo_ros2 robot_state_publisher.launch.py

# Terminal 3
cd ~/eternal_ws && source install/setup.bash && rviz2

# Terminal 4 (after RViz is configured)
cd ~/eternal_ws && source install/setup.bash && ros2 launch nav2_bringup navigation_launch.py use_sim_time:=True params_file:=/tmp/nav2_empty_world.yaml

# Then use "2D Nav Goal" in RViz to test!
```

---

**This will prove your navigation stack works before tackling complex warehouse obstacles!** 🎯
