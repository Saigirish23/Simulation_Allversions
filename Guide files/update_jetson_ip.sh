#!/bin/bash
# Helper script to update Jetson IP in all configuration files

echo "╔══════════════════════════════════════════════════════════════════╗"
echo "║     Jetson IP Configuration Helper                               ║"
echo "╚══════════════════════════════════════════════════════════════════╝"
echo ""

# Prompt for Jetson IP
read -p "Enter Jetson Nano IP address (e.g., 192.168.1.100): " JETSON_IP

if [ -z "$JETSON_IP" ]; then
    echo "ERROR: IP address cannot be empty"
    exit 1
fi

# Validate IP format
if ! [[ $JETSON_IP =~ ^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
    echo "ERROR: Invalid IP address format"
    exit 1
fi

# Prompt for Jetson username
read -p "Enter Jetson username (default: jetson): " JETSON_USER
JETSON_USER=${JETSON_USER:-jetson}

echo ""
echo "Configuration:"
echo "  Jetson IP:   $JETSON_IP"
echo "  Jetson User: $JETSON_USER"
echo ""
read -p "Proceed with update? (y/n): " -n 1 -r
echo

if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "Cancelled"
    exit 0
fi

# Files to update
FILES=(
    ~/bridge_setup.sh
    ~/launch_bridge.sh
    ~/jetson_control.sh
    ~/full_system_launch.sh
    ~/network_config.sh
    ~/verify_bridge.sh
    ~/ros1_bridge_ws/setup_bridge_env.sh
)

echo ""
echo "Updating configuration files..."
echo ""

for file in "${FILES[@]}"; do
    if [ -f "$file" ]; then
        # Backup original
        cp "$file" "${file}.backup"
        
        # Update IP
        sed -i "s/<REPLACE_WITH_JETSON_IP>/${JETSON_IP}/g" "$file"
        sed -i "s/JETSON_IP=\".*\"/JETSON_IP=\"${JETSON_IP}\"/g" "$file"
        
        # Update username
        sed -i "s/<REPLACE_WITH_JETSON_USERNAME>/${JETSON_USER}/g" "$file"
        sed -i "s/JETSON_USER=\".*\"/JETSON_USER=\"${JETSON_USER}\"/g" "$file"
        
        echo "✓ Updated: $file"
    else
        echo "⊙ Skipped: $file (not found)"
    fi
done

# Update bashrc environment
echo ""
echo "Updating ~/.bashrc with ROS environment..."

# Backup bashrc
cp ~/.bashrc ~/.bashrc.backup_bridge_setup

# Check if bridge config already exists
if ! grep -q "# ROS1 Bridge Configuration" ~/.bashrc; then
    cat >> ~/.bashrc << EOF

# ROS1 Bridge Configuration - Added by bridge setup $(date)
export JETSON_IP=${JETSON_IP}
export JETSON_USER=${JETSON_USER}

# ROS2 Humble
source /opt/ros/humble/setup.bash
source ~/eternal_ws/install/setup.bash

# ROS1 Bridge (after building)
if [ -f ~/ros1_bridge_ws/install/setup.bash ]; then
    source ~/ros1_bridge_ws/install/setup.bash
fi

# ROS1 Master (for bridge connection)
export ROS_MASTER_URI=http://\${JETSON_IP}:11311
export ROS_IP=\$(hostname -I | awk '{print \$1}')
export ROS_HOSTNAME=\$(hostname)

# ROS2 DDS Configuration
export ROS_DOMAIN_ID=0
export ROS_LOCALHOST_ONLY=0
EOF
    echo "✓ Added ROS environment to ~/.bashrc"
else
    echo "⊙ ROS environment already exists in ~/.bashrc"
fi

echo ""
echo "╔══════════════════════════════════════════════════════════════════╗"
echo "║  Configuration Update Complete!                                  ║"
echo "╚══════════════════════════════════════════════════════════════════╝"
echo ""
echo "Summary:"
echo "  • Updated ${#FILES[@]} configuration files"
echo "  • Backups saved with .backup extension"
echo "  • Updated ~/.bashrc with environment variables"
echo ""
echo "Updated files:"
for file in "${FILES[@]}"; do
    if [ -f "$file" ]; then
        echo "  ✓ $file"
    fi
done
echo ""
echo "Next steps:"
echo "  1. Reload environment: source ~/.bashrc"
echo "  2. Setup SSH keys:     ssh-copy-id ${JETSON_USER}@${JETSON_IP}"
echo "  3. Test connection:    ssh ${JETSON_USER}@${JETSON_IP} 'hostname -I'"
echo "  4. Configure network:  bash ~/network_config.sh"
echo "  5. Build bridge:       bash ~/bridge_setup.sh"
echo ""
echo "To verify Jetson is reachable:"
echo "  ping ${JETSON_IP}"
echo "  telnet ${JETSON_IP} 22"
echo ""
