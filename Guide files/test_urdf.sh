#!/bin/bash
# Test URDF file directly
env -i \
  HOME="$HOME" \
  USER="$USER" \
  PATH="/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin" \
  bash --noprofile --norc << 'EOF'
source /opt/ros/foxy/setup.bash
source /home/b24me1066/eternal_ws/install/setup.bash

echo "Testing consolidated URDF file:"
xacro /home/b24me1066/eternal_ws/install/scuttle_description_ros2/share/scuttle_description_ros2/urdf/scuttle.urdf > /tmp/test_scuttle_urdf.xml 2>&1
if [ $? -eq 0 ]; then
  echo "✓ SUCCESS: Generated $(wc -l < /tmp/test_scuttle_urdf.xml) lines of XML"
  echo "✓ Checking for required elements:"
  grep -c "<link" /tmp/test_scuttle_urdf.xml && echo "  - Links found"
  grep -c "<joint" /tmp/test_scuttle_urdf.xml && echo "  - Joints found"
else
  echo "✗ FAILED"
  tail -20 /tmp/test_scuttle_urdf.xml
fi
EOF
