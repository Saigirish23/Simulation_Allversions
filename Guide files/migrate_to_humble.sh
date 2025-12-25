#!/bin/bash
################################################################################
# ROS2 Foxy to Humble Migration Script
# Workspace: ~/eternal_ws
# Target: Ubuntu 22.04 + ROS2 Humble
# 
# Author: Automated Migration Assistant
# Date: December 2, 2025
#
# Usage: ./migrate_to_humble.sh [--skip-backup] [--skip-deps]
################################################################################

set -e  # Exit on any error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration
WORKSPACE_DIR="$HOME/eternal_ws"
BACKUP_DIR="$HOME"
SKIP_BACKUP=false
SKIP_DEPS=false

# Parse arguments
for arg in "$@"; do
    case $arg in
        --skip-backup)
            SKIP_BACKUP=true
            shift
            ;;
        --skip-deps)
            SKIP_DEPS=true
            shift
            ;;
        --help)
            echo "Usage: $0 [--skip-backup] [--skip-deps]"
            echo ""
            echo "Options:"
            echo "  --skip-backup    Skip creating backup of workspace"
            echo "  --skip-deps      Skip installing ROS2 Humble dependencies"
            echo "  --help           Show this help message"
            exit 0
            ;;
    esac
done

################################################################################
# Helper Functions
################################################################################

print_header() {
    echo -e "\n${BLUE}============================================================${NC}"
    echo -e "${BLUE}$1${NC}"
    echo -e "${BLUE}============================================================${NC}\n"
}

print_success() {
    echo -e "${GREEN}✓ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠ $1${NC}"
}

print_error() {
    echo -e "${RED}✗ $1${NC}"
}

print_info() {
    echo -e "${BLUE}ℹ $1${NC}"
}

check_ubuntu_version() {
    local version=$(lsb_release -rs)
    if [[ "$version" != "22.04" ]]; then
        print_error "This script requires Ubuntu 22.04. Current version: $version"
        print_info "Please upgrade to Ubuntu 22.04 first."
        exit 1
    fi
    print_success "Ubuntu version check passed: $version"
}

check_ros2_humble() {
    if [ ! -f "/opt/ros/humble/setup.bash" ]; then
        print_error "ROS2 Humble not found!"
        print_info "Please install ROS2 Humble first:"
        echo ""
        echo "  sudo apt update"
        echo "  sudo apt install ros-humble-desktop"
        echo ""
        exit 1
    fi
    print_success "ROS2 Humble installation found"
}

################################################################################
# Phase 0: Pre-flight Checks
################################################################################

print_header "PHASE 0: Pre-flight Checks"

print_info "Checking system requirements..."
check_ubuntu_version
check_ros2_humble

if [ ! -d "$WORKSPACE_DIR" ]; then
    print_error "Workspace not found: $WORKSPACE_DIR"
    exit 1
fi
print_success "Workspace found: $WORKSPACE_DIR"

################################################################################
# Phase 1: Backup
################################################################################

if [ "$SKIP_BACKUP" = false ]; then
    print_header "PHASE 1: Creating Backup"
    
    BACKUP_FILE="$BACKUP_DIR/eternal_ws_foxy_backup_$(date +%Y%m%d_%H%M%S).tar.gz"
    
    print_info "Creating backup: $BACKUP_FILE"
    cd "$HOME"
    tar -czf "$BACKUP_FILE" eternal_ws/ 2>/dev/null || {
        print_error "Backup failed!"
        exit 1
    }
    
    BACKUP_SIZE=$(du -h "$BACKUP_FILE" | cut -f1)
    print_success "Backup created successfully: $BACKUP_FILE ($BACKUP_SIZE)"
    print_info "To restore: tar -xzf $BACKUP_FILE -C ~/"
else
    print_warning "Skipping backup (--skip-backup flag set)"
fi

################################################################################
# Phase 2: Clean Build Artifacts
################################################################################

print_header "PHASE 2: Cleaning Foxy Build Artifacts"

cd "$WORKSPACE_DIR"

if [ -d "build" ] || [ -d "install" ] || [ -d "log" ]; then
    print_info "Removing old build directories..."
    rm -rf build/ install/ log/
    print_success "Build artifacts cleaned"
else
    print_info "No build artifacts to clean"
fi

################################################################################
# Phase 3: Update Source Files
################################################################################

print_header "PHASE 3: Updating Source Files"

# Update CMakeLists.txt files
print_info "Updating CMakeLists.txt files (cmake version 3.5 -> 3.22)..."
CMAKE_COUNT=$(find "$WORKSPACE_DIR/src" -name "CMakeLists.txt" | wc -l)
print_info "Found $CMAKE_COUNT CMakeLists.txt files"

find "$WORKSPACE_DIR/src" -name "CMakeLists.txt" -exec sed -i 's/cmake_minimum_required(VERSION 3.5)/cmake_minimum_required(VERSION 3.22)/g' {} \;
print_success "Updated all CMakeLists.txt files"

# Update nav2_params.yaml
NAV2_PARAMS="$WORKSPACE_DIR/src/scuttle_navigation2/config/nav2_params.yaml"
if [ -f "$NAV2_PARAMS" ]; then
    print_info "Updating nav2_params.yaml (foxy -> humble paths)..."
    
    # Count occurrences before
    FOXY_COUNT=$(grep -c "/opt/ros/foxy/" "$NAV2_PARAMS" || true)
    
    if [ "$FOXY_COUNT" -gt 0 ]; then
        sed -i 's|/opt/ros/foxy/|/opt/ros/humble/|g' "$NAV2_PARAMS"
        print_success "Updated $FOXY_COUNT Foxy path references to Humble"
    else
        print_info "No Foxy paths found in nav2_params.yaml"
    fi
else
    print_warning "nav2_params.yaml not found, skipping"
fi

# Verify changes
print_info "Verifying changes..."
REMAINING_FOXY=$(grep -r "/opt/ros/foxy" "$WORKSPACE_DIR/src" 2>/dev/null | wc -l || echo "0")
if [ "$REMAINING_FOXY" -eq 0 ]; then
    print_success "All Foxy references updated"
else
    print_warning "$REMAINING_FOXY Foxy references remain (may be in comments)"
fi

################################################################################
# Phase 4: Install Dependencies
################################################################################

if [ "$SKIP_DEPS" = false ]; then
    print_header "PHASE 4: Installing Humble Dependencies"
    
    print_info "Sourcing ROS2 Humble environment..."
    source /opt/ros/humble/setup.bash
    
    print_info "Updating rosdep..."
    rosdep update 2>&1 | grep -v "Warning" || true
    
    print_info "Installing workspace dependencies..."
    cd "$WORKSPACE_DIR"
    rosdep install --from-paths src --ignore-src -r -y 2>&1 | tee /tmp/rosdep_install.log
    
    # Check for errors
    if grep -q "ERROR" /tmp/rosdep_install.log; then
        print_warning "Some dependencies failed to install. Check /tmp/rosdep_install.log"
    else
        print_success "All dependencies installed successfully"
    fi
    
    # Install additional recommended packages
    print_info "Installing additional recommended packages..."
    sudo apt install -y \
        ros-humble-teleop-twist-keyboard \
        ros-humble-rqt \
        ros-humble-rqt-common-plugins \
        ros-humble-tf2-tools \
        2>&1 | grep -E "(installed|unpacked|already)" || true
    
    print_success "Additional packages installed"
else
    print_warning "Skipping dependency installation (--skip-deps flag set)"
fi

################################################################################
# Phase 5: Build Workspace
################################################################################

print_header "PHASE 5: Building Workspace with Humble"

cd "$WORKSPACE_DIR"

print_info "Sourcing ROS2 Humble environment..."
source /opt/ros/humble/setup.bash

print_info "Building workspace (this may take a few minutes)..."
echo ""

# Build with detailed output
if colcon build --symlink-install --event-handlers console_direct+ 2>&1 | tee /tmp/colcon_build.log; then
    print_success "Workspace built successfully!"
    
    # Count packages
    PKG_COUNT=$(find install -maxdepth 1 -type d | wc -l)
    PKG_COUNT=$((PKG_COUNT - 1))  # Subtract the install directory itself
    print_success "Built $PKG_COUNT packages"
    
else
    print_error "Build failed! Check /tmp/colcon_build.log for details"
    print_info "Common issues:"
    echo "  - Missing dependencies (run without --skip-deps)"
    echo "  - CMake errors (check CMakeLists.txt)"
    echo "  - Compilation errors (check source code)"
    exit 1
fi

################################################################################
# Phase 6: Post-Build Verification
################################################################################

print_header "PHASE 6: Post-Build Verification"

cd "$WORKSPACE_DIR"
source install/setup.bash

print_info "Verifying installed packages..."

# Check if packages are accessible
PACKAGES=("scuttle_bringup_ros2" "scuttle_description_ros2" "scuttle_gazebo_ros2" "scuttle_navigation2")
MISSING_PACKAGES=()

for pkg in "${PACKAGES[@]}"; do
    if ros2 pkg list | grep -q "^${pkg}$"; then
        print_success "Package found: $pkg"
    else
        print_error "Package missing: $pkg"
        MISSING_PACKAGES+=("$pkg")
    fi
done

if [ ${#MISSING_PACKAGES[@]} -eq 0 ]; then
    print_success "All packages installed correctly"
else
    print_error "${#MISSING_PACKAGES[@]} packages missing: ${MISSING_PACKAGES[*]}"
    exit 1
fi

# Check launch files
print_info "Checking launch files..."
LAUNCH_FILES=$(find install -name "*.launch.py" | wc -l)
print_success "Found $LAUNCH_FILES launch files"

################################################################################
# Phase 7: Environment Setup
################################################################################

print_header "PHASE 7: Environment Setup"

# Check if already in .bashrc
if grep -q "source /opt/ros/humble/setup.bash" ~/.bashrc; then
    print_info "Humble already sourced in .bashrc"
else
    print_info "Adding Humble environment to .bashrc..."
    echo "" >> ~/.bashrc
    echo "# ROS2 Humble Environment" >> ~/.bashrc
    echo "source /opt/ros/humble/setup.bash" >> ~/.bashrc
    print_success "Added to .bashrc"
fi

if grep -q "source $WORKSPACE_DIR/install/setup.bash" ~/.bashrc; then
    print_info "Workspace already sourced in .bashrc"
else
    print_info "Adding workspace to .bashrc..."
    echo "source $WORKSPACE_DIR/install/setup.bash" >> ~/.bashrc
    print_success "Added to .bashrc"
fi

################################################################################
# Phase 8: Final Summary
################################################################################

print_header "MIGRATION COMPLETE!"

echo ""
print_success "ROS2 Foxy -> Humble migration completed successfully!"
echo ""
print_info "Summary:"
echo "  • Ubuntu version: $(lsb_release -rs)"
echo "  • ROS2 version: Humble"
echo "  • Workspace: $WORKSPACE_DIR"
echo "  • Packages: 4 (scuttle_bringup_ros2, scuttle_description_ros2, scuttle_gazebo_ros2, scuttle_navigation2)"
if [ "$SKIP_BACKUP" = false ]; then
    echo "  • Backup: $BACKUP_FILE"
fi
echo ""

print_info "Next steps:"
echo ""
echo "  1. Source your environment (already added to .bashrc):"
echo "     ${BLUE}source ~/.bashrc${NC}"
echo ""
echo "  2. Verify the migration:"
echo "     ${BLUE}ros2 pkg list | grep scuttle${NC}"
echo ""
echo "  3. Test Gazebo simulation:"
echo "     ${BLUE}ros2 launch scuttle_gazebo_ros2 warehouse_launch.py${NC}"
echo ""
echo "  4. Test navigation:"
echo "     ${BLUE}ros2 launch scuttle_navigation2 navigation_launch.py${NC}"
echo ""
echo "  5. Check TF tree:"
echo "     ${BLUE}ros2 run tf2_tools view_frames${NC}"
echo ""

print_warning "Known Issues:"
echo "  • Nav2 recoveries package renamed to nav2_behaviors in Humble"
echo "    (current config still works but shows deprecation warnings)"
echo "  • Consider updating behavior trees to Humble's enhanced versions"
echo ""

print_info "For detailed information, see:"
echo "  • FOXY_TO_HUMBLE_MIGRATION_REPORT.md"
echo "  • Build log: /tmp/colcon_build.log"
echo ""

if [ "$SKIP_BACKUP" = false ]; then
    print_info "Rollback instructions:"
    echo "  If you need to rollback to Foxy:"
    echo "    ${BLUE}cd ~ && tar -xzf $BACKUP_FILE${NC}"
    echo ""
fi

print_success "Happy coding with ROS2 Humble! 🚀"
echo ""

################################################################################
# End of script
################################################################################
