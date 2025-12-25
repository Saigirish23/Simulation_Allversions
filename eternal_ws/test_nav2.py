#!/usr/bin/env python3

import os
from ament_index_python.packages import get_package_share_directory
from launch import LaunchDescription
from launch.actions import DeclareLaunchArgument, IncludeLaunchDescription
from launch.launch_description_sources import PythonLaunchDescriptionSource
from launch.substitutions import LaunchConfiguration

def generate_launch_description():
    use_sim_time = LaunchConfiguration('use_sim_time', default='true')
    
    # Map file path
    map_file = '/home/b24me1066/ws/maps/warehouse_map.yaml'
    
    # Params file from scuttle_navigation2
    params_file = os.path.join(
        get_package_share_directory('scuttle_navigation2'),
        'config',
        'nav2_params.yaml')
    
    # Nav2 bringup launch file
    nav2_launch_file_dir = os.path.join(
        get_package_share_directory('nav2_bringup'), 
        'launch')
    
    return LaunchDescription([
        DeclareLaunchArgument(
            'use_sim_time',
            default_value='true',
            description='Use simulation clock'),
        
        DeclareLaunchArgument(
            'map',
            default_value=map_file,
            description='Full path to map yaml file'),
        
        DeclareLaunchArgument(
            'params_file',
            default_value=params_file,
            description='Full path to nav2 params file'),
        
        # Launch Nav2 bringup
        IncludeLaunchDescription(
            PythonLaunchDescriptionSource(
                os.path.join(nav2_launch_file_dir, 'bringup_launch.py')),
            launch_arguments={
                'map': map_file,
                'use_sim_time': use_sim_time,
                'params_file': params_file,
                'autostart': 'true'
            }.items(),
        ),
    ])

if __name__ == '__main__':
    generate_launch_description()
