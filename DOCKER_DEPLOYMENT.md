# 🐳 Vervium CloudAI - Docker Containerization Guide

## Overview

This guide shows you how to containerize and run Vervium CloudAI in Docker, both locally and in Docker Sandbox.

**Your Docker Sandbox:** `sbx_001maefh7qfyfx3brbswb9yt0tp`

---

## 📦 What is Docker?

Docker is a platform for developing, shipping, and running applications in containers. Containers are:
- ✅ Lightweight and portable
- ✅ Consistent across environments
- ✅ Isolated from the host system
- ✅ Easy to scale and deploy

---

## 📁 Docker Files Created

### 1. Dockerfile
Multi-stage build for optimized image:
- **Stage 1 (Builder):** Compiles dependencies
- **Stage 2 (Runtime):** Minimal runtime image
- **Result:** Smaller, more secure image

### 2. .dockerignore
Excludes unnecessary files from the image:
- Virtual environments
- Git files
- Documentation
- IDE files

### 3. docker-compose.yml
Defines services, networks, and configuration:
- Port mapping
- Environment variables
- Health checks
- Restart policies

---

## 🚀 Option 1: Run in Docker Sandbox (Recommended)

### Access Your Docker Sandbox

Your Docker Sandbox is ready at:
**https://sandboxes.docker.com/sandboxes/sbx_001maefh7qfyfx3brbswb9yt0tp**

### Step 1: Connect to Sandbox

1. **Open the sandbox URL** in your browser
2. You'll see a terminal interface
3. The sandbox has Docker pre-installed

### Step 2: Clone Your Repository

```bash
# Clone from GitHub
git clone https://github.com/prakashkonangi543/vervium-cloudai.git

# Navigate to project
cd vervium-cloudai
```

### Step 3: Build the Docker Image

```bash
# Build the image
docker build -t vervium-cloudai:latest .

# This will:
# - Download base Python image
# - Install dependencies
# - Copy application code
# - Configure the container
```

**Expected output:**
```
[+] Building 45.2s (15/15) FINISHED
 => [internal] load build definition from Dockerfile
 => [internal] load .dockerignore
 => [internal] load metadata for docker.io/library/python:3.11-slim
 => [builder 1/5] FROM docker.io/library/python:3.11-slim
 => [builder 2/5] WORKDIR /app
 => [builder 3/5] RUN apt-get update && apt-get install
 => [builder 4/5] COPY requirements.txt .
 => [builder 5/5] RUN pip install --no-cache-dir --user -r requirements.txt
 => [stage-1 1/4] WORKDIR /app
 => [stage-1 2/4] COPY --from=builder /root/.local /root/.local
 => [stage-1 3/4] COPY app.py .
 => [stage-1 4/4] COPY templates/ templates/
 => exporting to image
 => => naming to docker.io/library/vervium-cloudai:latest
```

### Step 4: Run the Container

```bash
# Run the container
docker run -d \
  --name vervium-cloudai \
  -p 5000:5000 \
  vervium-cloudai:latest

# Explanation:
# -d          : Run in detached mode (background)
# --name      : Name the container
# -p 5000:5000: Map port 5000 from container to host
```

### Step 5: Verify It's Running

```bash
# Check container status
docker ps

# View logs
docker logs vervium-cloudai

# Test the app
curl http://localhost:5000/api/health
```

**Expected response:**
```json
{
  "service": "Vervium CloudAI",
  "status": "healthy",
  "timestamp": "2024-12-22T..."
}
```

### Step 6: Access the Application

In Docker Sandbox, you can access the app:

```bash
# Test health endpoint
curl http://localhost:5000/api/health

# Test text analysis
curl -X POST http://localhost:5000/api/analyze \
  -H "Content-Type: application/json" \
  -d '{"text":"Running in Docker!"}'

# View the web UI (if sandbox provides port forwarding)
# The sandbox may provide a URL to access port 5000
```

---

## 🖥️ Option 2: Run Locally with Docker Desktop

### Prerequisites

1. Install Docker Desktop:
   - **Mac:** https://docs.docker.com/desktop/install/mac-install/
   - **Windows:** https://docs.docker.com/desktop/install/windows-install/
   - **Linux:** https://docs.docker.com/desktop/install/linux-install/

2. Verify installation:
```bash
docker --version
docker-compose --version
```

### Build and Run

```bash
# Navigate to project
cd /Users/prakash/learning/tutorial

# Build the image
docker build -t vervium-cloudai:latest .

# Run the container
docker run -d \
  --name vervium-cloudai \
  -p 5000:5000 \
  -e SECRET_KEY=your-secret-key \
  vervium-cloudai:latest

# Or use docker-compose (easier)
docker-compose up -d
```

### Access Locally

```bash
# Test the app
curl http://localhost:5000/api/health

# Open in browser
open http://localhost:5000
```

---

## 🔧 Docker Commands Cheat Sheet

### Image Management

```bash
# Build image
docker build -t vervium-cloudai:latest .

# Build with tag
docker build -t vervium-cloudai:v1.0 .

# List images
docker images

# Remove image
docker rmi vervium-cloudai:latest

# View image details
docker inspect vervium-cloudai:latest

# View image layers
docker history vervium-cloudai:latest
```

### Container Management

```bash
# Run container
docker run -d --name vervium-cloudai -p 5000:5000 vervium-cloudai:latest

# List running containers
docker ps

# List all containers (including stopped)
docker ps -a

# Stop container
docker stop vervium-cloudai

# Start container
docker start vervium-cloudai

# Restart container
docker restart vervium-cloudai

# Remove container
docker rm vervium-cloudai

# Remove container (force)
docker rm -f vervium-cloudai
```

### Logs and Debugging

```bash
# View logs
docker logs vervium-cloudai

# Follow logs (live)
docker logs -f vervium-cloudai

# Last 50 lines
docker logs --tail 50 vervium-cloudai

# Execute command in container
docker exec vervium-cloudai ls -la

# Interactive shell in container
docker exec -it vervium-cloudai /bin/bash

# View container stats
docker stats vervium-cloudai

# Inspect container
docker inspect vervium-cloudai
```

### Docker Compose

```bash
# Start services
docker-compose up -d

# Stop services
docker-compose down

# View logs
docker-compose logs -f

# Rebuild and start
docker-compose up -d --build

# Stop and remove everything
docker-compose down -v
```

---

## 📊 Docker Image Details

### Image Size
- **Base Image:** Python 3.11-slim (~50MB)
- **Dependencies:** ~100MB
- **Application:** ~1MB
- **Total:** ~150-200MB

### Image Layers
1. Base Python image
2. System dependencies
3. Python packages
4. Application code
5. Configuration

### Multi-Stage Build Benefits
- ✅ Smaller final image (no build tools)
- ✅ Faster deployment
- ✅ More secure (fewer dependencies)
- ✅ Better caching

---

## 🌐 Deploy Docker Container to Cloud

### Deploy to Docker Hub

```bash
# Login to Docker Hub
docker login

# Tag image
docker tag vervium-cloudai:latest YOUR_USERNAME/vervium-cloudai:latest

# Push to Docker Hub
docker push YOUR_USERNAME/vervium-cloudai:latest

# Pull and run on any machine
docker pull YOUR_USERNAME/vervium-cloudai:latest
docker run -d -p 5000:5000 YOUR_USERNAME/vervium-cloudai:latest
```

### Deploy to AWS ECS

```bash
# Install AWS CLI and configure
aws configure

# Create ECR repository
aws ecr create-repository --repository-name vervium-cloudai

# Get login command
aws ecr get-login-password --region ap-southeast-2 | docker login --username AWS --password-stdin YOUR_ACCOUNT.dkr.ecr.ap-southeast-2.amazonaws.com

# Tag and push
docker tag vervium-cloudai:latest YOUR_ACCOUNT.dkr.ecr.ap-southeast-2.amazonaws.com/vervium-cloudai:latest
docker push YOUR_ACCOUNT.dkr.ecr.ap-southeast-2.amazonaws.com/vervium-cloudai:latest

# Deploy to ECS (via console or CLI)
```

### Deploy to Render with Docker

```bash
# Create render.yaml
cat > render.yaml << 'EOF'
services:
  - type: web
    name: vervium-cloudai
    env: docker
    repo: https://github.com/prakashkonangi543/vervium-cloudai
    dockerfilePath: ./Dockerfile
    envVars:
      - key: SECRET_KEY
        generateValue: true
EOF

# Push to GitHub and connect Render
```

---

## 🔒 Security Best Practices

### 1. Use Specific Base Image Version
```dockerfile
# Good - pinned version
FROM python:3.11.6-slim

# Avoid - latest tag
FROM python:latest
```

### 2. Run as Non-Root User
```dockerfile
# Add to Dockerfile
RUN useradd -m -u 1000 appuser
USER appuser
```

### 3. Scan for Vulnerabilities
```bash
# Scan image
docker scan vervium-cloudai:latest

# Or use Trivy
trivy image vervium-cloudai:latest
```

### 4. Use Environment Variables for Secrets
```bash
# Never hardcode secrets
docker run -e SECRET_KEY=$(cat secret.txt) ...

# Or use Docker secrets
docker secret create my_secret secret.txt
```

---

## 🧪 Testing the Docker Container

### Unit Tests in Container

```bash
# Run tests
docker run --rm vervium-cloudai:latest python -m pytest

# Or add to Dockerfile
RUN pip install pytest
RUN pytest
```

### Integration Tests

```bash
# Start container
docker run -d --name test-app -p 5000:5000 vervium-cloudai:latest

# Wait for startup
sleep 5

# Run tests
curl http://localhost:5000/api/health
curl -X POST http://localhost:5000/api/analyze -H "Content-Type: application/json" -d '{"text":"test"}'

# Cleanup
docker rm -f test-app
```

---

## 📈 Performance Optimization

### 1. Multi-Stage Builds (Already Implemented)
Reduces image size by 50-70%

### 2. Layer Caching
```dockerfile
# Copy requirements first (changes less frequently)
COPY requirements.txt .
RUN pip install -r requirements.txt

# Copy code last (changes more frequently)
COPY . .
```

### 3. Use .dockerignore
Exclude unnecessary files from build context

### 4. Minimize Layers
```dockerfile
# Good - single RUN command
RUN apt-get update && apt-get install -y \
    package1 \
    package2 \
    && rm -rf /var/lib/apt/lists/*

# Bad - multiple layers
RUN apt-get update
RUN apt-get install -y package1
RUN apt-get install -y package2
```

---

## 🔄 Development Workflow

### Local Development with Docker

```bash
# Mount local code for live reload
docker run -d \
  --name vervium-dev \
  -p 5000:5000 \
  -v $(pwd):/app \
  -e FLASK_ENV=development \
  vervium-cloudai:latest \
  python app.py
```

### Hot Reload Setup

```dockerfile
# Development Dockerfile
FROM python:3.11-slim

WORKDIR /app
COPY requirements.txt .
RUN pip install -r requirements.txt
RUN pip install watchdog

COPY . .

ENV FLASK_ENV=development
CMD ["python", "app.py"]
```

---

## 📊 Monitoring Docker Containers

### Container Stats

```bash
# Real-time stats
docker stats vervium-cloudai

# Format output
docker stats --format "table {{.Container}}\t{{.CPUPerc}}\t{{.MemUsage}}"
```

### Health Checks

```bash
# Check health
docker inspect --format='{{.State.Health.Status}}' vervium-cloudai

# View health check logs
docker inspect --format='{{json .State.Health}}' vervium-cloudai | jq
```

### Logging

```bash
# Configure logging driver
docker run -d \
  --name vervium-cloudai \
  --log-driver json-file \
  --log-opt max-size=10m \
  --log-opt max-file=3 \
  -p 5000:5000 \
  vervium-cloudai:latest
```

---

## 🐛 Troubleshooting

### Container Won't Start

```bash
# Check logs
docker logs vervium-cloudai

# Common issues:
# - Port already in use: Change -p 5001:5000
# - Permission denied: Check file permissions
# - Missing dependencies: Rebuild image
```

### Can't Access Application

```bash
# Check if container is running
docker ps

# Check port mapping
docker port vervium-cloudai

# Test from inside container
docker exec vervium-cloudai curl http://localhost:5000/api/health
```

### Image Build Fails

```bash
# Clean build (no cache)
docker build --no-cache -t vervium-cloudai:latest .

# Check .dockerignore
cat .dockerignore

# Verify files are copied
docker run --rm vervium-cloudai:latest ls -la
```

---

## ✅ Docker Sandbox Workflow Summary

**Complete workflow for Docker Sandbox:**

```bash
# 1. Access sandbox
# Visit: https://sandboxes.docker.com/sandboxes/sbx_001maefh7qfyfx3brbswb9yt0tp

# 2. Clone repository
git clone https://github.com/prakashkonangi543/vervium-cloudai.git
cd vervium-cloudai

# 3. Build image
docker build -t vervium-cloudai:latest .

# 4. Run container
docker run -d --name vervium-cloudai -p 5000:5000 vervium-cloudai:latest

# 5. Test application
curl http://localhost:5000/api/health
curl -X POST http://localhost:5000/api/analyze \
  -H "Content-Type: application/json" \
  -d '{"text":"Containerized app!"}'

# 6. View logs
docker logs -f vervium-cloudai

# 7. Stop container
docker stop vervium-cloudai

# 8. Cleanup
docker rm vervium-cloudai
docker rmi vervium-cloudai:latest
```

---

## 🎓 What You'll Learn

By containerizing your app, you'll understand:

✅ **Docker fundamentals** - Images, containers, layers  
✅ **Multi-stage builds** - Optimized images  
✅ **Container orchestration** - docker-compose  
✅ **Port mapping** - Network configuration  
✅ **Environment variables** - Configuration management  
✅ **Health checks** - Container monitoring  
✅ **Docker commands** - Build, run, debug  
✅ **Cloud deployment** - Docker Hub, ECR, ECS  

---

## 📚 Additional Resources

- [Docker Documentation](https://docs.docker.com/)
- [Docker Hub](https://hub.docker.com/)
- [Dockerfile Best Practices](https://docs.docker.com/develop/develop-images/dockerfile_best-practices/)
- [Docker Compose Documentation](https://docs.docker.com/compose/)

---

## 🎯 Next Steps

1. ✅ Run in Docker Sandbox
2. ⬜ Install Docker Desktop locally
3. ⬜ Push image to Docker Hub
4. ⬜ Deploy to AWS ECS
5. ⬜ Set up Kubernetes
6. ⬜ Implement CI/CD with Docker

---

**Start containerizing now!** 🐳

**Docker Sandbox:** https://sandboxes.docker.com/sandboxes/sbx_001maefh7qfyfx3brbswb9yt0tp
