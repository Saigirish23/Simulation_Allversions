#!/bin/bash
# Test xacro in isolated environment
env -i \
  HOME="$HOME" \
  USER="$USER" \
  PATH="/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin" \
  bash --noprofile --norc << 'EOF'
source /opt/ros/foxy/setup.bash
source /home/b24me1066/eternal_ws/install/setup.bash
xacro /home/b24me1066/eternal_ws/install/scuttle_description_ros2/share/scuttle_description_ros2/urdf/scuttle.xacro > /tmp/test_scuttle.urdf 2>&1
if [ $? -eq 0 ]; then
  echo "✓ SUCCESS: Generated $(wc -l < /tmp/test_scuttle.urdf) lines of URDF"
  echo "✓ First few lines:"
  head -5 /tmp/test_scuttle.urdf
else
  echo "✗ FAILED"
  cat /tmp/test_scuttle.urdf
fi
EOF
