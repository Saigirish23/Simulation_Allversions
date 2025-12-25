# CMake generated Testfile for 
# Source directory: /home/b24me1066/ros1_noetic_ws/src/ros_comm/tools/rosnode
# Build directory: /home/b24me1066/ros1_noetic_ws/build_isolated/rosnode
# 
# This file includes the relevant testing commands required for 
# testing this directory and lists subdirectories to be tested as well.
add_test(_ctest_rosnode_rostest_test_rosnode.test "/home/b24me1066/ros1_noetic_ws/build_isolated/rosnode/catkin_generated/env_cached.sh" "/usr/bin/python3" "/home/b24me1066/ros1_noetic_ws/install_isolated/share/catkin/cmake/test/run_tests.py" "/home/b24me1066/ros1_noetic_ws/build_isolated/rosnode/test_results/rosnode/rostest-test_rosnode.xml" "--return-code" "/usr/bin/python3 /home/b24me1066/ros1_noetic_ws/install_isolated/share/rostest/cmake/../../../bin/rostest --pkgdir=/home/b24me1066/ros1_noetic_ws/src/ros_comm/tools/rosnode --package=rosnode --results-filename test_rosnode.xml --results-base-dir \"/home/b24me1066/ros1_noetic_ws/build_isolated/rosnode/test_results\" /home/b24me1066/ros1_noetic_ws/src/ros_comm/tools/rosnode/test/rosnode.test ")
set_tests_properties(_ctest_rosnode_rostest_test_rosnode.test PROPERTIES  _BACKTRACE_TRIPLES "/home/b24me1066/ros1_noetic_ws/install_isolated/share/catkin/cmake/test/tests.cmake;160;add_test;/home/b24me1066/ros1_noetic_ws/install_isolated/share/rostest/cmake/rostest-extras.cmake;52;catkin_run_tests_target;/home/b24me1066/ros1_noetic_ws/src/ros_comm/tools/rosnode/CMakeLists.txt;10;add_rostest;/home/b24me1066/ros1_noetic_ws/src/ros_comm/tools/rosnode/CMakeLists.txt;0;")
subdirs("gtest")
