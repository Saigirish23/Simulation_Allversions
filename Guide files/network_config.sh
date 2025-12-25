#!/bin/bash
# Network Configuration and Firewall Setup for ROS1/ROS2 Bridge

echo "========================================================================"
echo "Network Configuration for ROS1 Bridge"
echo "========================================================================"
echo ""

# Get current machine IP
GCP_IP=$(hostname -I | awk '{print $1}')
echo "GCP VM IP: $GCP_IP"
echo ""

JETSON_IP="<REPLACE_WITH_JETSON_IP>"
echo "Jetson IP: $JETSON_IP"
echo ""

echo "========================================================================"
echo "STEP 1: GCP Firewall Configuration"
echo "========================================================================"
echo ""
echo "Required ports:"
echo "  • 11311 (TCP)  - ROS1 Master"
echo "  • 33333+ (TCP) - ROS1 Node communication"
echo "  • 7400-7500 (UDP) - ROS2 DDS discovery"
echo "  • 22 (TCP)     - SSH"
echo ""

echo "Option A: Configure via GCP Console"
echo "-----------------------------------"
echo "1. Go to: https://console.cloud.google.com/networking/firewalls"
echo "2. Create ingress rule:"
echo "   Name: ros-bridge-ingress"
echo "   Targets: All instances (or specific tag)"
echo "   Source: ${JETSON_IP}/32"
echo "   Protocols: tcp:11311,tcp:33333-34000,udp:7400-7500"
echo ""

echo "Option B: Using gcloud CLI (if available)"
echo "------------------------------------------"
cat << 'GCLOUD_CMD'
gcloud compute firewall-rules create ros-bridge-ingress \
    --direction=INGRESS \
    --priority=1000 \
    --network=default \
    --action=ALLOW \
    --rules=tcp:11311,tcp:33333-34000,udp:7400-7500 \
    --source-ranges=JETSON_IP/32
GCLOUD_CMD
echo ""

echo "Option C: Local firewall (ufw)"
echo "-------------------------------"
echo "Run these commands:"
echo ""
echo "sudo ufw allow from ${JETSON_IP} to any port 11311 proto tcp"
echo "sudo ufw allow from ${JETSON_IP} to any port 33333:34000 proto tcp"
echo "sudo ufw allow 7400:7500/udp"
echo "sudo ufw reload"
echo ""

read -p "Configure local firewall now? (y/n): " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    sudo ufw allow from ${JETSON_IP} to any port 11311 proto tcp
    sudo ufw allow from ${JETSON_IP} to any port 33333:34000 proto tcp
    sudo ufw allow 7400:7500/udp
    sudo ufw allow 22/tcp  # Ensure SSH stays open
    sudo ufw reload
    echo "✓ Firewall rules added"
fi

echo ""
echo "========================================================================"
echo "STEP 2: Jetson Firewall Configuration (via SSH)"
echo "========================================================================"
echo ""

read -p "Configure Jetson firewall? (requires SSH) (y/n): " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    JETSON_USER="<REPLACE_WITH_JETSON_USERNAME>"
    
    ssh ${JETSON_USER}@${JETSON_IP} << 'EOF'
        echo "Configuring Jetson firewall..."
        sudo ufw allow 11311/tcp comment 'ROS Master'
        sudo ufw allow 33333:34000/tcp comment 'ROS nodes'
        sudo ufw allow 7400:7500/udp comment 'DDS discovery'
        sudo ufw allow 22/tcp comment 'SSH'
        sudo ufw reload
        echo "✓ Jetson firewall configured"
EOF
fi

echo ""
echo "========================================================================"
echo "STEP 3: SSH Tunnel Setup (Alternative to Direct Connection)"
echo "========================================================================"
echo ""
echo "If direct ROS_MASTER_URI connection fails, use SSH tunnel:"
echo ""
echo "Create tunnel script: ~/ssh_tunnel.sh"
cat > ~/ssh_tunnel.sh << EOF
#!/bin/bash
# SSH Tunnel for ROS Master
JETSON_USER="<REPLACE_WITH_JETSON_USERNAME>"
JETSON_IP="${JETSON_IP}"

echo "Creating SSH tunnel to Jetson ROS Master..."
ssh -L 11311:localhost:11311 \\
    -L 33333:localhost:33333 \\
    -L 33334:localhost:33334 \\
    -N -f \\
    \${JETSON_USER}@\${JETSON_IP}

echo "✓ Tunnel established"
echo "Update ROS_MASTER_URI to: http://localhost:11311"
EOF

chmod +x ~/ssh_tunnel.sh

echo "Created: ~/ssh_tunnel.sh"
echo ""
echo "To use tunnel:"
echo "  1. Run: ~/ssh_tunnel.sh"
echo "  2. Set: export ROS_MASTER_URI=http://localhost:11311"
echo "  3. Run: ~/launch_bridge.sh"
echo ""

echo ""
echo "========================================================================"
echo "STEP 4: Network Connectivity Tests"
echo "========================================================================"
echo ""

echo "Testing connection to Jetson..."
if ping -c 3 ${JETSON_IP} &>/dev/null; then
    echo "✓ Ping successful to ${JETSON_IP}"
else
    echo "✗ Cannot ping ${JETSON_IP}"
    echo "  Check: Network connectivity, Jetson powered on, firewall rules"
fi

echo ""
echo "Testing ROS Master port (requires Jetson roscore running)..."
if timeout 2 bash -c "echo > /dev/tcp/${JETSON_IP}/11311" 2>/dev/null; then
    echo "✓ Port 11311 is reachable on Jetson"
else
    echo "✗ Port 11311 not reachable"
    echo "  1. Ensure roscore is running on Jetson"
    echo "  2. Check firewall allows incoming on 11311"
    echo "  3. Try SSH tunnel method"
fi

echo ""
echo "Testing SSH access..."
JETSON_USER="<REPLACE_WITH_JETSON_USERNAME>"
if timeout 5 ssh -o ConnectTimeout=3 ${JETSON_USER}@${JETSON_IP} "echo 'SSH OK'" 2>/dev/null; then
    echo "✓ SSH connection successful"
else
    echo "✗ SSH connection failed"
    echo "  Setup: ssh-copy-id ${JETSON_USER}@${JETSON_IP}"
fi

echo ""
echo "========================================================================"
echo "STEP 5: Environment Configuration Summary"
echo "========================================================================"
echo ""

echo "GCP VM Environment Variables (add to ~/.bashrc):"
cat << ENV_VARS
# ROS2 Humble
source /opt/ros/humble/setup.bash
source ~/eternal_ws/install/setup.bash
source ~/ros1_bridge_ws/install/setup.bash

# ROS1 Network (for bridge)
export ROS_MASTER_URI=http://${JETSON_IP}:11311
export ROS_IP=${GCP_IP}
export ROS_HOSTNAME=$(hostname)

# ROS2 Network
export ROS_DOMAIN_ID=0
export ROS_LOCALHOST_ONLY=0
ENV_VARS

echo ""
echo "Jetson Environment Variables (add to ~/.bashrc on Jetson):"
cat << JETSON_ENV
# ROS1 Noetic
source /opt/ros/noetic/setup.bash
source ~/ws3/devel/setup.bash

# Network Configuration
export ROS_IP=${JETSON_IP}
export ROS_MASTER_URI=http://${JETSON_IP}:11311
export ROS_HOSTNAME=${JETSON_IP}
JETSON_ENV

echo ""
echo "========================================================================"
echo "Configuration Complete!"
echo "========================================================================"
echo ""
echo "Next steps:"
echo "  1. Add environment variables to ~/.bashrc"
echo "  2. Test connection: ~/launch_bridge.sh --print-pairs"
echo "  3. Launch system: ~/full_system_launch.sh"
