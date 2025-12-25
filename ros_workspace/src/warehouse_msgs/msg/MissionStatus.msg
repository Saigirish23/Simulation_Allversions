# Mission Status Message
bool mission_active           # Is mission currently running
int32 current_waypoint        # Current waypoint index
int32 total_waypoints         # Total number of waypoints
float32 progress_percent      # Mission progress percentage
float32 elapsed_seconds       # Time elapsed in current session
float32 cumulative_seconds    # Total time including previous sessions
float32 remaining_seconds     # Time remaining before timeout
bool time_warning             # True if less than 5 minutes remaining
int32 racks_completed         # Number of racks scanned
int32 total_qr_detected       # Total QR codes detected
string current_rack_id        # Currently processing rack
string mission_state          # State: "idle", "navigating", "scanning", "complete", "aborted"
