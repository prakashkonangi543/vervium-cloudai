#!/bin/bash

# Vervium CloudAI - Docker Sandbox Quick Start
# Copy and paste these commands into your Docker Sandbox terminal

# Sandbox ID: sbx_001maefh7qfyfx3brbswb9yt0tp
# URL: https://sandboxes.docker.com/sandboxes/sbx_001maefh7qfyfx3brbswb9yt0tp

echo "╔══════════════════════════════════════════════════════════════╗"
echo "║                                                              ║"
echo "║        Vervium CloudAI - Docker Sandbox Setup               ║"
echo "║                                                              ║"
echo "╚══════════════════════════════════════════════════════════════╝"
echo ""

# Step 1: Clone Repository
echo "📥 Step 1: Cloning repository..."
git clone https://github.com/prakashkonangi543/vervium-cloudai.git
cd vervium-cloudai

echo "✅ Repository cloned!"
echo ""

# Step 2: Build Docker Image
echo "🏗️  Step 2: Building Docker image..."
echo "This may take 2-3 minutes..."
docker build -t vervium-cloudai:latest .

echo "✅ Image built successfully!"
echo ""

# Step 3: Run Container
echo "🚀 Step 3: Starting container..."
docker run -d \
  --name vervium-cloudai \
  -p 8080:8080 \
  -e SECRET_KEY=docker-sandbox-secret-key \
  vervium-cloudai:latest

echo "✅ Container started!"
echo ""

# Step 4: Wait for startup
echo "⏳ Waiting for application to start..."
sleep 10

# Step 5: Test Application
echo "🧪 Step 4: Testing application..."
echo ""

echo "Health Check:"
curl -s http://localhost:8080/api/health | python3 -m json.tool
echo ""

echo "Text Analysis Test:"
curl -s -X POST http://localhost:8080/api/analyze \
  -H "Content-Type: application/json" \
  -d '{"text":"Running Vervium CloudAI in Docker!"}' | python3 -m json.tool
echo ""

# Display info
echo "╔══════════════════════════════════════════════════════════════╗"
echo "║                                                              ║"
echo "║            ✅ DOCKER CONTAINER RUNNING! ✅                   ║"
echo "║                                                              ║"
echo "╚══════════════════════════════════════════════════════════════╝"
echo ""

echo "📊 Container Info:"
docker ps --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"
echo ""

echo "📝 Useful Commands:"
echo ""
echo "View logs:"
echo "  docker logs -f vervium-cloudai"
echo ""
echo "Test health:"
echo "  curl http://localhost:8080/api/health"
echo ""
echo "Test analysis:"
echo "  curl -X POST http://localhost:8080/api/analyze \\"
echo "    -H 'Content-Type: application/json' \\"
echo "    -d '{\"text\":\"Your text here\"}'"
echo ""
echo "Stop container:"
echo "  docker stop vervium-cloudai"
echo ""
echo "Remove container:"
echo "  docker rm vervium-cloudai"
echo ""
echo "Remove image:"
echo "  docker rmi vervium-cloudai:latest"
echo ""

echo "🎉 Vervium CloudAI is now running in Docker!"
