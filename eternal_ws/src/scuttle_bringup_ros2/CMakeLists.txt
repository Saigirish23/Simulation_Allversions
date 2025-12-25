cmake_minimum_required(VERSION 3.22)
project(scuttle_bringup_ros2)

# Default to C++14
if(NOT CMAKE_CXX_STANDARD)
  set(CMAKE_CXX_STANDARD 14)
endif()

if(CMAKE_COMPILER_IS_GNUCXX OR CMAKE_CXX_COMPILER_ID MATCHES "Clang")
  add_compile_options(-Wall -Wextra -Wpedantic)
endif()

# Find ament packages
find_package(ament_cmake REQUIRED)

# Install directories
install(DIRECTORY 
  launch 
  param
  DESTINATION share/${PROJECT_NAME}/
)

ament_package()
