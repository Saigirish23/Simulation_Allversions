# CMake generated Testfile for 
# Source directory: /home/b24me1066/ros1_noetic_ws/src/ros_comm/test/test_roslib_comm
# Build directory: /home/b24me1066/ros1_noetic_ws/build_isolated/test_roslib_comm
# 
# This file includes the relevant testing commands required for 
# testing this directory and lists subdirectories to be tested as well.
add_test(_ctest_test_roslib_comm_nosetests_test "/home/b24me1066/ros1_noetic_ws/build_isolated/test_roslib_comm/catkin_generated/env_cached.sh" "/usr/bin/python3" "/home/b24me1066/ros1_noetic_ws/install_isolated/share/catkin/cmake/test/run_tests.py" "/home/b24me1066/ros1_noetic_ws/build_isolated/test_roslib_comm/test_results/test_roslib_comm/nosetests-test.xml" "--return-code" "\"/usr/bin/cmake\" -E make_directory /home/b24me1066/ros1_noetic_ws/build_isolated/test_roslib_comm/test_results/test_roslib_comm" "/usr/bin/nosetests3 -P --process-timeout=60 --where=/home/b24me1066/ros1_noetic_ws/src/ros_comm/test/test_roslib_comm/test --with-xunit --xunit-file=/home/b24me1066/ros1_noetic_ws/build_isolated/test_roslib_comm/test_results/test_roslib_comm/nosetests-test.xml")
set_tests_properties(_ctest_test_roslib_comm_nosetests_test PROPERTIES  _BACKTRACE_TRIPLES "/home/b24me1066/ros1_noetic_ws/install_isolated/share/catkin/cmake/test/tests.cmake;160;add_test;/home/b24me1066/ros1_noetic_ws/install_isolated/share/catkin/cmake/test/nosetests.cmake;83;catkin_run_tests_target;/home/b24me1066/ros1_noetic_ws/src/ros_comm/test/test_roslib_comm/CMakeLists.txt;32;catkin_add_nosetests;/home/b24me1066/ros1_noetic_ws/src/ros_comm/test/test_roslib_comm/CMakeLists.txt;0;")
subdirs("gtest")
