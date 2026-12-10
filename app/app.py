
import os
import socket

from flask import Flask, jsonify
from prometheus_flask_exporter import PrometheusMetrics

app = Flask(__name__)

APP_VERSION = os.getenv("APP_VERSION", "1.0")
ENVIRONMENT = os.getenv("ENVIRONMENT", "blue")

# Initialize Prometheus metrics
metrics = PrometheusMetrics(app)

# Add application information as a metric
metrics.info(
    "application_info",
    "Application information",
    version=APP_VERSION,
    environment=ENVIRONMENT
)

@app.route("/")
def home():
    return jsonify({
        "message": "Blue-Green Deployment System",
        "version": APP_VERSION,
        "environment": ENVIRONMENT,
        "hostname": socket.gethostname()
    })

@app.route("/health")
def health():
    return jsonify({
        "status": "healthy",
        "version": APP_VERSION
    }), 200

@app.route("/version")
def version():
    return jsonify({
        "version": APP_VERSION,
        "environment": ENVIRONMENT
    })

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000)

