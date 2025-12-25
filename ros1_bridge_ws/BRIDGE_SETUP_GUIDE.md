# ROS1/ROS2 Bridge Setup Guide

## Prerequisites Setup (One-time)

### 1. Add Jetson IP to VM Loopback
```bash
sudo ip addr add 172.31.8.149/32 dev lo
```

### 2. Start Reverse SSH Tunnel from Jetson
On the Jetson, run:
```bash
ssh -N \
  -R 11311:localhost:11311 \
  -R 40803:localhost:40803 \
  -R 42861:localhost:42861 \
  -R 43299:localhost:43299 \
  -R 52535:localhost:52535 \
  -R 58865:localhost:58865 \
  -R 38405:localhost:38405 \
  -R 38935:localhost:38935 \
  -R 54861:localhost:54861 \
  ubuntu@34.131.86.12
```

Keep this running in background or use `screen`/`tmux`.

## Usage

### Verify Connection
```bash
~/ros1_bridge_ws/verify_connection.sh
```

### Start Dynamic Bridge (Recommended)
Auto-discovers all compatible topics:
```bash
~/ros1_bridge_ws/start_dynamic_bridge.sh
```

### Start Static Bridge (Force specific topics)
Manually bridges /scan, /odom, /tf:
```bash
~/ros1_bridge_ws/start_static_bridge.sh
```

## Verify Bridge is Working

In a new terminal:
```bash
source ~/ros1_bridge_ws/setup_bridge_env.sh

# Check ROS2 topics (should see bridged topics)
ros2 topic list

# Echo ROS2 scan data
ros2 topic echo /scan

# Check TF tree
ros2 run tf2_tools view_frames
```

## Integration with Navigation

Once bridge is running, you can use the Jetson's sensors with Nav2:

```bash
# Terminal 1: Bridge (already running)
~/ros1_bridge_ws/start_dynamic_bridge.sh

# Terminal 2: Launch Nav2 (uses bridged /scan, /odom, /tf)
cd ~/eternal_ws && source install/setup.bash
ros2 launch nav2_bringup navigation_launch.py \
  use_sim_time:=False \
  params_file:=~/eternal_ws/src/scuttle_navigation2/config/nav2_params.yaml

# Terminal 3: RViz
rviz2
```

## Troubleshooting

### "Cannot connect to ROS1 Master"
- Check reverse SSH tunnel is running on Jetson
- Verify loopback alias: `ip addr show lo | grep 172.31.8.149`
- Test connection: `rostopic list`

### "No topics bridged"
- ROS1 and ROS2 message types must match
- Check with: `ros2 run ros1_bridge dynamic_bridge --print-pairs`

### Bridge crashes
- Ensure both ROS1 and ROS2 are sourced correctly
- Check: `echo $ROS_MASTER_URI` should be `http://localhost:11311`
- Check: `echo $ROS_VERSION` (after sourcing should show 2)

