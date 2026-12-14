# Zero-Downtime Blue-Green Deployment System

A containerized Blue-Green deployment system built using Docker, Docker Compose, Nginx, Prometheus, and Grafana. This project demonstrates how to deploy application updates with minimal downtime, switch traffic between two environments, and monitor application and container performance in real time.

## 🚀 Project Overview

This project implements a Blue-Green deployment strategy using two identical application environments:

- **Blue Environment:** Runs application version 1.0.
- **Green Environment:** Runs application version 2.0.

Nginx acts as a reverse proxy and routes incoming traffic to the currently active environment.

Instead of stopping the existing application during deployment, traffic can be switched between Blue and Green by updating the Nginx configuration and reloading Nginx.

Prometheus collects application and container metrics, while Grafana provides real-time monitoring dashboards.

## 🏗️ Architecture

```text
                 User / Client
                       |
                       v
                 Nginx Reverse Proxy
                       |
              Active Environment
                 /          \
                /            \
          Blue App          Green App
          Version 1.0       Version 2.0
                \            /
                 \          /
                   Prometheus
                       |
                       v
                    Grafana

              cAdvisor
                  |
                  v
          Container Metrics
                  |
                  v
               Prometheus
```

## 🛠️ Technologies Used

| Technology | Purpose |
|---|---|
| Python Flask | Application development |
| Docker | Containerization |
| Docker Compose | Multi-container orchestration |
| Nginx | Reverse proxy and traffic switching |
| Prometheus | Metrics collection |
| Grafana | Monitoring dashboards |
| cAdvisor | Container resource monitoring |
| Git & GitHub | Version control |

## ✨ Key Features

### 1. Blue-Green Deployment

- Two independent application environments.
- Separate application versions.
- Switch traffic between Blue and Green.
- Minimize deployment downtime.
- Keep the inactive environment available for rollback.

### 2. Easy Environment Switching

A custom shell script simplifies traffic switching.

Switch to Green:

```bash
./switch.sh green
```

Switch to Blue:

```bash
./switch.sh blue
```

The script updates the Nginx active configuration and reloads Nginx.

### 3. Real-Time Monitoring with Prometheus and Grafana

The monitoring dashboard includes:

- Blue and Green application availability.
- Container CPU usage.
- Container memory usage.
- HTTP requests per second.
- P95 HTTP response latency.
- HTTP error rate.

### 4. Container Monitoring with cAdvisor

cAdvisor provides container-level resource metrics, including:

- CPU utilization.
- Memory consumption.
- Network activity.
- Filesystem usage.

## 📂 Project Structure

```text
blue-green-deployment/
│
├── app/
│   ├── app.py
│   └── requirements.txt
│
├── nginx/
│   ├── active.conf
│   └── nginx.conf
│
├── monitoring/
│   └── prometheus/
│       └── prometheus.yml
│
├── .github/
│   └── workflows/
│       └── ci.yml
│
├── docker-compose.yml
├── Dockerfile
├── switch.sh
└── README.md
```

## ⚙️ Prerequisites

Install the following:

- Docker
- Docker Compose
- Git
- Linux, Ubuntu, or WSL

Verify Docker installation:

```bash
docker --version
docker compose version
```

## 🚀 Getting Started

### Step 1: Clone the Repository

```bash
git clone https://github.com/BhuvanXcode/Zero-Downtime-Blue-Green-Deployment-System.git
```

### Step 2: Navigate to the Project

```bash
cd Zero-Downtime-Blue-Green-Deployment-System
```

### Step 3: Start All Services

```bash
docker compose up -d
```

### Step 4: Check Running Containers

```bash
docker compose ps
```

## 🌐 Access the Services

| Service | URL |
|---|---|
| Application | http://localhost |
| Prometheus | http://localhost:9090 |
| Grafana | http://localhost:3000 |
| cAdvisor | http://localhost:8080 |

## 🔄 Blue-Green Traffic Switching

Check the currently active environment:

```bash
cat nginx/active.conf
```

Switch to Green:

```bash
./switch.sh green
```

Verify:

```bash
curl http://localhost
```

Switch back to Blue:

```bash
./switch.sh blue
```

Verify:

```bash
curl http://localhost
```

## 📊 Monitoring and Metrics

Prometheus collects application metrics exposed by Flask and container metrics exposed by cAdvisor.

### Useful Prometheus Queries

**HTTP Requests Per Second**

```promql
sum by (job) (rate(flask_http_request_total[2m]))
```

**P95 Response Latency**

```promql
histogram_quantile(
  0.95,
  sum by (le, job) (
    rate(flask_http_request_duration_seconds_bucket[5m])
  )
)
```

**HTTP Error Rate**

```promql
sum by (job) (
  rate(flask_http_request_total{status=~"4..|5.."}[5m])
)
```

**Container CPU Usage**

```promql
rate(container_cpu_usage_seconds_total[5m]) * 100
```

**Container Memory Usage**

```promql
container_memory_usage_bytes / 1024 / 1024
```

## 🧪 Testing and Demonstration

### Generate Continuous Traffic

```bash
while true; do
  curl -s http://localhost/ > /dev/null
  sleep 0.2
done
```

### Simulate HTTP Errors

```bash
curl -i http://localhost/invalid-page
```

This generates an HTTP 404 response that can be observed in the Grafana HTTP Error Rate panel.

### Demonstrate Blue-Green Switching

1. Start the application and monitoring services.
2. Open the application in a browser.
3. Open the Grafana dashboard.
4. Start continuous traffic generation.
5. Switch from Blue to Green.
6. Observe the application version change.
7. Observe the traffic distribution in Grafana.
8. Switch back to Blue and observe the changes again.

## 🛑 Stop the Project

Stop and remove the running containers:

```bash
docker compose down
```

## 🎯 Project Objectives

This project demonstrates practical DevOps concepts:

- Containerization and orchestration.
- Blue-Green deployment strategy.
- Reverse proxy configuration.
- Traffic switching and rollback.
- Application observability.
- Infrastructure and container monitoring.
- Prometheus metrics collection.
- Grafana dashboard visualization.


GitHub: [BhuvanXcode](https://github.com/BhuvanXcode)

---

⭐ If you find this project useful, consider giving the repository a star!
