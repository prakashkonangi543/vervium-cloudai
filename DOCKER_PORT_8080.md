# 🐳 Docker Quick Start - Port 8080

## Your Docker Sandbox

**Sandbox ID:** `sbx_001maefh7qfyfx3brbswb9yt0tp`

**URL:** https://sandboxes.docker.com/sandboxes/sbx_001maefh7qfyfx3brbswb9yt0tp

---

## ⚡ Fast Deploy (5 Minutes)

### Complete Commands (Copy & Paste)

```bash
# Clone repository
git clone https://github.com/prakashkonangi543/vervium-cloudai.git
cd vervium-cloudai

# Build Docker image
docker build -t vervium-cloudai:latest .

# Run container on port 8080
docker run -d --name vervium-cloudai -p 8080:8080 vervium-cloudai:latest

# Wait for startup
sleep 10

# Test health endpoint
curl http://localhost:8080/api/health

# Test text analysis
curl -X POST http://localhost:8080/api/analyze \
  -H "Content-Type: application/json" \
  -d '{"text":"Running on port 8080!"}'
```

---

## 🎯 Key Configuration

**Port Configuration:**
- **Internal:** 8080 (inside container)
- **External:** 8080 (host machine)
- **Mapping:** `-p 8080:8080`

**Environment Variables:**
- `PORT=8080` (set in Dockerfile)
- `SECRET_KEY` (optional, for production)

---

## 📋 Essential Commands

### Build & Run
```bash
# Build
docker build -t vervium-cloudai:latest .

# Run on port 8080
docker run -d --name vervium-cloudai -p 8080:8080 vervium-cloudai:latest

# Run with custom secret
docker run -d \
  --name vervium-cloudai \
  -p 8080:8080 \
  -e SECRET_KEY=my-secret-key \
  vervium-cloudai:latest
```

### Test Endpoints
```bash
# Health check
curl http://localhost:8080/api/health

# Text analysis
curl -X POST http://localhost:8080/api/analyze \
  -H "Content-Type: application/json" \
  -d '{"text":"Testing port 8080"}'

# Prediction
curl -X POST http://localhost:8080/api/predict \
  -H "Content-Type: application/json" \
  -d '{"input":"sample data"}'
```

### Container Management
```bash
# View logs
docker logs vervium-cloudai

# Follow logs (live)
docker logs -f vervium-cloudai

# Check status
docker ps

# Stop container
docker stop vervium-cloudai

# Start container
docker start vervium-cloudai

# Remove container
docker rm -f vervium-cloudai
```

---

## 🔧 Use Different Port

If port 8080 is busy, map to a different external port:

```bash
# Use port 3000 on host, 8080 in container
docker run -d --name vervium-cloudai -p 3000:8080 vervium-cloudai:latest

# Test on new port
curl http://localhost:3000/api/health

# Or use port 9000
docker run -d --name vervium-cloudai -p 9000:8080 vervium-cloudai:latest
curl http://localhost:9000/api/health
```

---

## 🐳 Docker Compose (Port 8080)

```bash
# Start with docker-compose
docker-compose up -d

# Access on port 8080
curl http://localhost:8080/api/health

# View logs
docker-compose logs -f

# Stop
docker-compose down
```

---

## 📊 Expected Output

### Health Check
```bash
curl http://localhost:8080/api/health
```

**Response:**
```json
{
  "service": "Vervium CloudAI",
  "status": "healthy",
  "timestamp": "2024-12-22T..."
}
```

### Text Analysis
```bash
curl -X POST http://localhost:8080/api/analyze \
  -H "Content-Type: application/json" \
  -d '{"text":"Docker on port 8080"}'
```

**Response:**
```json
{
  "text": "Docker on port 8080",
  "length": 21,
  "word_count": 4,
  "sentiment": "neutral",
  "processed_at": "2024-12-22T..."
}
```

---

## 🔍 Verify Container

```bash
# Check if container is running
docker ps

# Expected output shows:
# PORTS: 0.0.0.0:8080->8080/tcp

# Check port mapping
docker port vervium-cloudai

# Expected output:
# 8080/tcp -> 0.0.0.0:8080
```

---

## 🐛 Troubleshooting

### Port 8080 Already in Use

```bash
# Check what's using port 8080
lsof -i :8080

# Or on Linux
netstat -tuln | grep 8080

# Solution 1: Stop the other service
# Solution 2: Use different external port
docker run -d --name vervium-cloudai -p 9000:8080 vervium-cloudai:latest
```

### Container Won't Start

```bash
# View logs
docker logs vervium-cloudai

# Check if image exists
docker images | grep vervium-cloudai

# Rebuild if needed
docker build --no-cache -t vervium-cloudai:latest .
```

### Can't Access Application

```bash
# Test from inside container
docker exec vervium-cloudai curl http://localhost:8080/api/health

# If works inside but not outside:
# - Check firewall
# - Verify port mapping: docker port vervium-cloudai
# - Check if Docker daemon is running
```

---

## ✅ Quick Verification Checklist

- [ ] Docker Sandbox opened
- [ ] Repository cloned
- [ ] Image built successfully
- [ ] Container running on port 8080
- [ ] `docker ps` shows port mapping `8080->8080`
- [ ] Health check returns 200 OK
- [ ] Text analysis working
- [ ] Logs accessible

---

## 🎓 What Changed from Port 5000

**Dockerfile:**
- `EXPOSE 8080` (was 5000)
- `ENV PORT=8080` (added)
- `gunicorn --bind 0.0.0.0:8080` (was 5000)
- Health check uses port 8080

**docker-compose.yml:**
- `ports: - "8080:8080"` (was "5000:5000")
- Health check uses port 8080

**All Commands:**
- `localhost:8080` (was localhost:5000)
- `-p 8080:8080` (was -p 5000:5000)

---

## 🚀 Complete Workflow

```bash
# 1. Access Docker Sandbox
# Visit: https://sandboxes.docker.com/sandboxes/sbx_001maefh7qfyfx3brbswb9yt0tp

# 2. Clone & Build
git clone https://github.com/prakashkonangi543/vervium-cloudai.git
cd vervium-cloudai
docker build -t vervium-cloudai:latest .

# 3. Run on port 8080
docker run -d --name vervium-cloudai -p 8080:8080 vervium-cloudai:latest

# 4. Test
sleep 10
curl http://localhost:8080/api/health

# 5. View in action
curl -X POST http://localhost:8080/api/analyze \
  -H "Content-Type: application/json" \
  -d '{"text":"Containerized on port 8080!"}'

# 6. Check logs
docker logs -f vervium-cloudai
```

---

## 📚 Documentation

- **Full Guide:** DOCKER_DEPLOYMENT.md
- **Quick Start:** DOCKER_QUICK_START.md
- **Sandbox Steps:** DOCKER_SANDBOX_INSTRUCTIONS.md
- **This Guide:** DOCKER_PORT_8080.md

---

## 💡 Pro Tips

1. **Port 8080** is a common alternative to 80/443
2. **Kubernetes** often uses 8080 by default
3. **Many firewalls** allow 8080 without special rules
4. **Microservices** commonly use 8080
5. **Easy to remember** and type

---

**Your app is now configured for port 8080!** 🎉

**Start deploying:** https://sandboxes.docker.com/sandboxes/sbx_001maefh7qfyfx3brbswb9yt0tp
