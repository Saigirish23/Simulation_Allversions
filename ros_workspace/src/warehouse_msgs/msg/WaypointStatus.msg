# Waypoint Status Message
int32 waypoint_id              # Waypoint identifier
string waypoint_name           # Human-readable name
geometry_msgs/Pose target_pose # Target pose
string status                  # Status: "pending", "navigating", "validating", "scanning", "complete", "failed"
float32 distance_to_target     # Distance remaining to target (meters)
float32 position_error         # Position validation error (meters)
float32 orientation_error      # Orientation validation error (degrees)
int32 retry_count              # Number of retry attempts
