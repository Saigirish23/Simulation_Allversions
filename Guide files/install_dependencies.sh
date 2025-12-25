#!/bin/bash
# Install missing ROS2 Foxy dependencies for the fixed launch file

echo "Installing missing ROS2 Foxy dependencies..."
echo ""

sudo apt update

echo "Installing ros-foxy-xacro (required for xacro Python API)..."
sudo apt install -y ros-foxy-xacro

echo ""
echo "Installing ros-foxy-gazebo-ros-pkgs (provides gzserver.launch.py)..."
sudo apt install -y ros-foxy-gazebo-ros-pkgs

echo ""
echo "Installing ros-foxy-robot-state-publisher..."
sudo apt install -y ros-foxy-robot-state-publisher

echo ""
echo "═══════════════════════════════════════════════════"
echo "✓ Dependencies installed!"
echo "═══════════════════════════════════════════════════"
echo ""
echo "Now rebuild your workspace:"
echo "  cd ~/eternal_ws"
echo "  colcon build --symlink-install"
echo ""
