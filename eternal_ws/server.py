from flask import Flask, jsonify, send_file
import json
import os

app = Flask(__name__)

BASE_DIR = os.path.dirname(os.path.abspath(__file__))

@app.get("/")
def home():
    return send_file(os.path.join(BASE_DIR, "index.html"))

@app.get("/qrs")
def get_qrs():
    with open(os.path.join(BASE_DIR, "scanned_qrs.json"), "r") as f:
        data = json.load(f)
    return jsonify(data)

app.run(host="0.0.0.0", port=5000)
