# 🐳 Docker Quick Start - 5 Minutes

## Your Docker Sandbox

**Sandbox ID:** `sbx_001maefh7qfyfx3brbswb9yt0tp`

**URL:** https://sandboxes.docker.com/sandboxes/sbx_001maefh7qfyfx3brbswb9yt0tp

---

## ⚡ Fast Track (Copy & Paste)

### Step 1: Access Docker Sandbox
1. Open: https://sandboxes.docker.com/sandboxes/sbx_001maefh7qfyfx3brbswb9yt0tp
2. Wait for terminal to load

### Step 2: Clone & Build

```bash
# Clone repository
git clone https://github.com/prakashkonangi543/vervium-cloudai.git
cd vervium-cloudai

# Build Docker image (takes 2-3 minutes)
docker build -t vervium-cloudai:latest .

# Run container
docker run -d --name vervium-cloudai -p 5000:5000 vervium-cloudai:latest

# Wait for startup
sleep 10

# Test it!
curl http://localhost:5000/api/health
```

### Step 3: Verify

```bash
# Check container status
docker ps

# View logs
docker logs vervium-cloudai

# Test text analysis
curl -X POST http://localhost:5000/api/analyze \
  -H "Content-Type: application/json" \
  -d '{"text":"Running in Docker!"}'
```

---

## 🎯 What You Get

**Docker Image Contains:**
- ✅ Python 3.11
- ✅ Flask 3.0.0
- ✅ Gunicorn 21.2.0
- ✅ Vervium CloudAI app
- ✅ All dependencies

**Image Size:** ~150-200MB  
**Startup Time:** ~10 seconds  
**Ports:** 5000 (HTTP)

---

## 📋 Essential Commands

```bash
# Build
docker build -t vervium-cloudai:latest .

# Run
docker run -d --name vervium-cloudai -p 5000:5000 vervium-cloudai:latest

# Stop
docker stop vervium-cloudai

# Start
docker start vervium-cloudai

# Logs
docker logs -f vervium-cloudai

# Remove
docker rm -f vervium-cloudai

# List images
docker images

# List containers
docker ps -a
```

---

## 🧪 Test Commands

```bash
# Health check
curl http://localhost:5000/api/health

# Text analysis
curl -X POST http://localhost:5000/api/analyze \
  -H "Content-Type: application/json" \
  -d '{"text":"Testing Docker deployment!"}'

# Prediction
curl -X POST http://localhost:5000/api/predict \
  -H "Content-Type: application/json" \
  -d '{"input":"sample data"}'
```

---

## 🐛 Troubleshooting

**Container won't start?**
```bash
docker logs vervium-cloudai
```

**Port already in use?**
```bash
docker run -d --name vervium-cloudai -p 5001:5000 vervium-cloudai:latest
curl http://localhost:5001/api/health
```

**Need to rebuild?**
```bash
docker stop vervium-cloudai
docker rm vervium-cloudai
docker rmi vervium-cloudai:latest
docker build -t vervium-cloudai:latest .
docker run -d --name vervium-cloudai -p 5000:5000 vervium-cloudai:latest
```

---

## 🎓 What You Learned

By containerizing your app:

✅ Docker image creation  
✅ Multi-stage builds  
✅ Port mapping  
✅ Container management  
✅ Docker commands  
✅ Containerized deployment  

---

## 📊 Comparison

| Method | Setup Time | Portability | Isolation |
|--------|------------|-------------|-----------|
| **Docker** | 5 min | ⭐⭐⭐⭐⭐ | ⭐⭐⭐⭐⭐ |
| EC2 | 15 min | ⭐⭐⭐ | ⭐⭐⭐ |
| Render | 5 min | ⭐⭐⭐⭐ | ⭐⭐⭐⭐ |

---

## 🚀 Next Steps

1. ✅ Run in Docker Sandbox
2. ⬜ Install Docker Desktop
3. ⬜ Push to Docker Hub
4. ⬜ Deploy with docker-compose
5. ⬜ Orchestrate with Kubernetes

---

## 📖 Full Documentation

- **DOCKER_DEPLOYMENT.md** - Comprehensive guide
- **Dockerfile** - Image definition
- **docker-compose.yml** - Multi-container setup

---

**Time to containerize:** ~5 minutes ⏱️

**Start now:** https://sandboxes.docker.com/sandboxes/sbx_001maefh7qfyfx3brbswb9yt0tp
