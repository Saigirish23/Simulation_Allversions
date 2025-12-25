import cv2
from pyzbar.pyzbar import decode
import numpy as np
import json
import os
from datetime import datetime

JSON_FILE = "scanned_qrs.json"

# --------------------------
# INIT JSON
# --------------------------
if not os.path.exists(JSON_FILE):
    with open(JSON_FILE, "w") as f:
        json.dump({"qr_codes": []}, f, indent=4)

def save_to_json(qr_text):
    with open(JSON_FILE, "r") as f:
        data = json.load(f)

    # avoid duplicates
    for item in data["qr_codes"]:
        if item["value"] == qr_text:
            return

    sno = len(data["qr_codes"]) + 1
    timestamp = datetime.now().strftime("%Y-%m-%d %H:%M:%S")

    data["qr_codes"].append({
        "sno": sno,
        "value": qr_text,
        "time": timestamp
    })

    with open(JSON_FILE, "w") as f:
        json.dump(data, f, indent=4)

    print(f"[ADDED] #{sno} → {qr_text}")


# --------------------------
# Enhancer + Decoder
# --------------------------
def enhance(img):
    gray = cv2.cvtColor(img, cv2.COLOR_BGR2GRAY)
    sharp = cv2.GaussianBlur(gray, (0,0), 3)
    sharp = cv2.addWeighted(gray, 1.8, sharp, -0.8, 0)
    return sharp

def try_decode(img):
    qrs = decode(img)
    if qrs:
        return qrs[0].data.decode()

    det = cv2.QRCodeDetector()
    data, pts, _ = det.detectAndDecode(img)
    if data:
        return data

    return None


# --------------------------
# CAMERA
# --------------------------
cap = cv2.VideoCapture(0)
cap.set(3, 1280)
cap.set(4, 720)
cap.set(cv2.CAP_PROP_FPS, 60)

frame_count = 0

print("QR Scanner Running...")


# --------------------------
# MAIN LOOP
# --------------------------
while True:
    ret, frame = cap.read()
    if not ret:
        break

    frame_count += 1
    gray = cv2.cvtColor(frame, cv2.COLOR_BGR2GRAY)

    # heavy enhancement every 2nd frame
    if frame_count % 2 == 0:
        processed = enhance(frame)
    else:
        processed = gray

    decoded = (
        try_decode(processed) or
        try_decode(cv2.resize(processed, None, fx=0.75, fy=0.75))
    )

    if decoded:
        save_to_json(decoded)
        cv2.putText(frame, decoded, (50, 50),
                    cv2.FONT_HERSHEY_SIMPLEX, 1.2, (0,255,0), 3)

    cv2.imshow("QR Scanner", frame)

    if cv2.waitKey(5) & 0xFF == ord('q'):
        break

cap.release()
cv2.destroyAllWindows()
