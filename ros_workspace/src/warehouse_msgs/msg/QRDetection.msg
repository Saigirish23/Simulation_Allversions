# QR Code Detection Message
string rack_id          # Rack identifier (e.g., "R01")
string shelf_id         # Shelf identifier (e.g., "S2")
string item_code        # Item code (e.g., "ITM430")
string full_code        # Complete QR code string
float32 height_cm       # Height at which QR was detected (cm)
geometry_msgs/Pose pose # 3D pose in map frame
string timestamp        # Detection timestamp
