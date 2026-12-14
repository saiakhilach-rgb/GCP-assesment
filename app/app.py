import os
import socket
from flask import Flask, jsonify

app = Flask(__name__)

@app.route("/")
def home():
    return jsonify(
        app="web-app-b",
        version=os.environ.get("APP_VERSION", "1.0"),
        pod=socket.gethostname(),
        cluster=os.environ.get("CLUSTER_NAME", "unknown"),
    )

@app.route("/healthz")
def healthz():
    return "ok", 200

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=8080)
