cmake_minimum_required(VERSION 3.8)
project(warehouse_hmi)

if(CMAKE_COMPILER_IS_GNUCXX OR CMAKE_CXX_COMPILER_ID MATCHES "Clang")
  add_compile_options(-Wall -Wextra -Wpedantic)
endif()

# Find dependencies
find_package(ament_cmake REQUIRED)
find_package(rclpy REQUIRED)
find_package(std_msgs REQUIRED)
find_package(geometry_msgs REQUIRED)
find_package(nav_msgs REQUIRED)
find_package(sensor_msgs REQUIRED)
find_package(diagnostic_msgs REQUIRED)
find_package(tf2_msgs REQUIRED)
find_package(warehouse_msgs REQUIRED)

# Install Python backend
install(PROGRAMS
  backend/ros2_bridge.py
  DESTINATION lib/${PROJECT_NAME}
)

# Install backend configuration files
install(DIRECTORY
  backend/
  DESTINATION share/${PROJECT_NAME}/backend
  FILES_MATCHING
  PATTERN "*.json"
  PATTERN "*.txt"
  PATTERN "*.md"
)

# Install frontend (entire React/Vue application)
install(DIRECTORY
  frontend/
  DESTINATION share/${PROJECT_NAME}/frontend
  PATTERN "node_modules" EXCLUDE
  PATTERN ".git" EXCLUDE
)

# Install main README
install(FILES
  README.md
  DESTINATION share/${PROJECT_NAME}
)

if(BUILD_TESTING)
  find_package(ament_lint_auto REQUIRED)
  ament_lint_auto_find_test_dependencies()
endif()

ament_package()
