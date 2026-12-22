# 🐳 Docker Sandbox - Complete Instructions

## Your Docker Sandbox

**Sandbox ID:** `sbx_001maefh7qfyfx3brbswb9yt0tp`

**Direct Link:** https://sandboxes.docker.com/sandboxes/sbx_001maefh7qfyfx3brbswb9yt0tp

---

## ⚡ Quick Deploy (Copy & Paste All Commands)

```bash
# Step 1: Clone repository
git clone https://github.com/prakashkonangi543/vervium-cloudai.git
cd vervium-cloudai

# Step 2: Build Docker image
docker build -t vervium-cloudai:latest .

# Step 3: Run container
docker run -d --name vervium-cloudai -p 5000:5000 vervium-cloudai:latest

# Step 4: Wait for startup
sleep 10

# Step 5: Test application
curl http://localhost:5000/api/health

# Step 6: Test text analysis
curl -X POST http://localhost:5000/api/analyze \
  -H "Content-Type: application/json" \
  -d '{"text":"Containerized with Docker!"}'

# Step 7: View logs
docker logs vervium-cloudai

# Step 8: Check container status
docker ps
```

**Total Time:** ~5 minutes ⏱️

---

## 📋 Detailed Step-by-Step

### 1. Access Docker Sandbox

1. Click: https://sandboxes.docker.com/sandboxes/sbx_001maefh7qfyfx3brbswb9yt0tp
2. Wait for terminal to load
3. You'll see a command prompt ready to use

### 2. Clone Repository

```bash
git clone https://github.com/prakashkonangi543/vervium-cloudai.git
cd vervium-cloudai
ls -la
```

**What you'll see:**
```
Cloning into 'vervium-cloudai'...
remote: Enumerating objects...
remote: Counting objects...
remote: Compressing objects...
remote: Total 100% (...)
Unpacking objects: 100% (...)
```

### 3. Build Docker Image

```bash
docker build -t vervium-cloudai:latest .
```

**Build process (2-3 minutes):**
- Downloads Python base image
- Installs system dependencies
- Installs Python packages
- Copies application code
- Configures container

**Expected output:**
```
[+] Building 45.2s
 => [internal] load build definition
 => [internal] load .dockerignore
 => [internal] load metadata
 => [builder 1/5] FROM docker.io/library/python:3.11-slim
 => [builder 2/5] WORKDIR /app
 => [builder 3/5] RUN apt-get update
 => [builder 4/5] COPY requirements.txt .
 => [builder 5/5] RUN pip install
 => [stage-1 1/4] WORKDIR /app
 => [stage-1 2/4] COPY --from=builder
 => [stage-1 3/4] COPY app.py .
 => [stage-1 4/4] COPY templates/
 => exporting to image
 => naming to docker.io/library/vervium-cloudai:latest
```

### 4. Verify Image

```bash
docker images
```

**You'll see:**
```
REPOSITORY          TAG       IMAGE ID       CREATED         SIZE
vervium-cloudai     latest    abc123def456   2 minutes ago   180MB
```

### 5. Run Container

```bash
docker run -d --name vervium-cloudai -p 5000:5000 vervium-cloudai:latest
```

**Output:** Container ID (e.g., `a1b2c3d4e5f6...`)

**Flags explained:**
- `-d` : Run in background (detached)
- `--name` : Give it a friendly name
- `-p 5000:5000` : Map port 5000 (container:host)
- `vervium-cloudai:latest` : Image to run

### 6. Check Container Status

```bash
docker ps
```

**You'll see:**
```
CONTAINER ID   IMAGE                   STATUS         PORTS                    NAMES
a1b2c3d4e5f6   vervium-cloudai:latest  Up 10 seconds  0.0.0.0:5000->5000/tcp   vervium-cloudai
```

### 7. Test Application

```bash
# Health check
curl http://localhost:5000/api/health
```

**Expected response:**
```json
{
  "service": "Vervium CloudAI",
  "status": "healthy",
  "timestamp": "2024-12-22T07:30:00.123456"
}
```

```bash
# Text analysis
curl -X POST http://localhost:5000/api/analyze \
  -H "Content-Type: application/json" \
  -d '{"text":"Testing Docker deployment!"}'
```

**Expected response:**
```json
{
  "text": "Testing Docker deployment!",
  "length": 27,
  "word_count": 3,
  "sentiment": "neutral",
  "processed_at": "2024-12-22T07:30:05.789012"
}
```

### 8. View Logs

```bash
# View all logs
docker logs vervium-cloudai

# Follow logs (live)
docker logs -f vervium-cloudai

# Press Ctrl+C to exit
```

---

## 🔧 Management Commands

### Stop Container

```bash
docker stop vervium-cloudai
```

### Start Container

```bash
docker start vervium-cloudai
```

### Restart Container

```bash
docker restart vervium-cloudai
```

### Remove Container

```bash
# Stop first
docker stop vervium-cloudai

# Then remove
docker rm vervium-cloudai
```

### Execute Commands in Container

```bash
# Run a command
docker exec vervium-cloudai ls -la

# Interactive shell
docker exec -it vervium-cloudai /bin/bash

# Inside container:
ls
pwd
python --version
exit
```

### View Container Details

```bash
# Full details
docker inspect vervium-cloudai

# Specific info
docker inspect vervium-cloudai --format='{{.State.Status}}'
docker inspect vervium-cloudai --format='{{.NetworkSettings.IPAddress}}'
```

---

## 🧪 Additional Tests

### Test All Endpoints

```bash
# 1. Health
curl http://localhost:5000/api/health

# 2. Text Analysis
curl -X POST http://localhost:5000/api/analyze \
  -H "Content-Type: application/json" \
  -d '{"text":"Docker makes deployment easy!"}'

# 3. Prediction
curl -X POST http://localhost:5000/api/predict \
  -H "Content-Type: application/json" \
  -d '{"input":"sample data"}'
```

### Performance Test

```bash
# Response time
time curl http://localhost:5000/api/health

# Multiple requests
for i in {1..10}; do
  curl -s http://localhost:5000/api/health | grep status
done
```

---

## 🐛 Troubleshooting

### Container Won't Start

```bash
# Check logs for errors
docker logs vervium-cloudai

# Common issues:
# - Port 5000 already in use
# - Missing dependencies (rebuild image)
```

### Port Already in Use

```bash
# Use different port
docker run -d --name vervium-cloudai -p 5001:5000 vervium-cloudai:latest

# Test with new port
curl http://localhost:5001/api/health
```

### Container Crashes

```bash
# Check exit code
docker ps -a | grep vervium-cloudai

# View logs
docker logs vervium-cloudai

# Restart
docker restart vervium-cloudai
```

### Need to Rebuild

```bash
# Stop and remove container
docker stop vervium-cloudai
docker rm vervium-cloudai

# Remove old image
docker rmi vervium-cloudai:latest

# Rebuild
docker build -t vervium-cloudai:latest .

# Run again
docker run -d --name vervium-cloudai -p 5000:5000 vervium-cloudai:latest
```

---

## 📊 Docker Stats

### Monitor Resource Usage

```bash
# Real-time stats
docker stats vervium-cloudai

# Press Ctrl+C to exit
```

**You'll see:**
```
CONTAINER ID   NAME              CPU %   MEM USAGE / LIMIT    MEM %    NET I/O
a1b2c3d4e5f6   vervium-cloudai   0.50%   50MiB / 7.776GiB    0.63%    5kB / 2kB
```

### Container Information

```bash
# Disk usage
docker system df

# Container size
docker ps -s
```

---

## 🌐 Advanced Usage

### Environment Variables

```bash
docker run -d \
  --name vervium-cloudai \
  -p 5000:5000 \
  -e SECRET_KEY=my-secret-key \
  -e FLASK_ENV=production \
  vervium-cloudai:latest
```

### Volume Mounting (for development)

```bash
# Mount local code
docker run -d \
  --name vervium-dev \
  -p 5000:5000 \
  -v $(pwd):/app \
  vervium-cloudai:latest
```

### Using docker-compose

```bash
# Start with compose
docker-compose up -d

# View logs
docker-compose logs -f

# Stop
docker-compose down
```

---

## 🎓 What You Learned

By completing this, you now know:

✅ Docker image building  
✅ Container creation & management  
✅ Port mapping  
✅ Container logging & debugging  
✅ Docker commands  
✅ Containerized deployment  
✅ Health check testing  

---

## 📈 Comparison

| Deployment | Setup | Consistency | Portability |
|------------|-------|-------------|-------------|
| **Docker** | 5 min | ⭐⭐⭐⭐⭐ | ⭐⭐⭐⭐⭐ |
| AWS EC2 | 15 min | ⭐⭐⭐ | ⭐⭐⭐ |
| Render | 5 min | ⭐⭐⭐⭐ | ⭐⭐⭐⭐ |

---

## ✅ Success Checklist

- [ ] Accessed Docker Sandbox
- [ ] Cloned repository
- [ ] Built Docker image successfully
- [ ] Container running
- [ ] Health check passing
- [ ] Text analysis working
- [ ] Logs accessible
- [ ] Can stop/start container

---

## 🚀 Next Steps

After mastering Docker Sandbox:

1. **Install Docker Desktop** locally
2. **Push to Docker Hub** for sharing
3. **Deploy to AWS ECS** for production
4. **Use Kubernetes** for orchestration
5. **Set up CI/CD** with GitHub Actions

---

## 📚 Documentation

- **Full Guide:** DOCKER_DEPLOYMENT.md
- **Quick Reference:** DOCKER_QUICK_START.md
- **Dockerfile:** See project root
- **docker-compose:** See project root

---

## 💡 Pro Tips

1. **Tag versions:** `docker build -t vervium-cloudai:v1.0 .`
2. **Clean up:** `docker system prune -a`
3. **Save image:** `docker save vervium-cloudai:latest > image.tar`
4. **Load image:** `docker load < image.tar`
5. **Inspect layers:** `docker history vervium-cloudai:latest`

---

**Time to complete:** 5 minutes  
**Container size:** ~180MB  
**Startup time:** ~10 seconds  

**Start now!** 🐳
