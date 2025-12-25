# CMake generated Testfile for 
# Source directory: /home/b24me1066/ros1_noetic_ws/src/image_common/camera_info_manager
# Build directory: /home/b24me1066/ros1_noetic_ws/build_isolated/camera_info_manager
# 
# This file includes the relevant testing commands required for 
# testing this directory and lists subdirectories to be tested as well.
add_test(_ctest_camera_info_manager_rostest_tests_unit_test.test "/home/b24me1066/ros1_noetic_ws/build_isolated/camera_info_manager/catkin_generated/env_cached.sh" "/usr/bin/python3" "/home/b24me1066/ros1_noetic_ws/install_isolated/share/catkin/cmake/test/run_tests.py" "/home/b24me1066/ros1_noetic_ws/build_isolated/camera_info_manager/test_results/camera_info_manager/rostest-tests_unit_test.xml" "--return-code" "/usr/bin/python3 /home/b24me1066/ros1_noetic_ws/install_isolated/share/rostest/cmake/../../../bin/rostest --pkgdir=/home/b24me1066/ros1_noetic_ws/src/image_common/camera_info_manager --package=camera_info_manager --results-filename tests_unit_test.xml --results-base-dir \"/home/b24me1066/ros1_noetic_ws/build_isolated/camera_info_manager/test_results\" /home/b24me1066/ros1_noetic_ws/src/image_common/camera_info_manager/tests/unit_test.test ")
set_tests_properties(_ctest_camera_info_manager_rostest_tests_unit_test.test PROPERTIES  _BACKTRACE_TRIPLES "/home/b24me1066/ros1_noetic_ws/install_isolated/share/catkin/cmake/test/tests.cmake;160;add_test;/home/b24me1066/ros1_noetic_ws/install_isolated/share/rostest/cmake/rostest-extras.cmake;52;catkin_run_tests_target;/home/b24me1066/ros1_noetic_ws/src/image_common/camera_info_manager/CMakeLists.txt;38;add_rostest;/home/b24me1066/ros1_noetic_ws/src/image_common/camera_info_manager/CMakeLists.txt;0;")
subdirs("gtest")
