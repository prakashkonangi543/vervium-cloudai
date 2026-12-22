# 🧹 Docker Cleanup Guide

## Remove Old Folder and Start Fresh

### Quick Cleanup Commands

```bash
# Stop and remove container
docker stop vervium-cloudai 2>/dev/null || true
docker rm vervium-cloudai 2>/dev/null || true

# Remove Docker image
docker rmi vervium-cloudai:latest 2>/dev/null || true

# Remove old folder
cd ~
rm -rf vervium-cloudai

# Now start fresh
git clone https://github.com/prakashkonangi543/vervium-cloudai.git
cd vervium-cloudai
```

---

## Step-by-Step Cleanup

### 1. Stop Running Container

```bash
# Check if container is running
docker ps

# Stop the container
docker stop vervium-cloudai
```

### 2. Remove Container

```bash
# Remove stopped container
docker rm vervium-cloudai

# Or force remove (even if running)
docker rm -f vervium-cloudai
```

### 3. Remove Docker Image

```bash
# List images
docker images

# Remove the image
docker rmi vervium-cloudai:latest

# Or force remove
docker rmi -f vervium-cloudai:latest
```

### 4. Remove Folder

```bash
# Go to parent directory
cd ~

# Remove the folder
rm -rf vervium-cloudai

# Verify it's gone
ls -la | grep vervium
```

### 5. Start Fresh

```bash
# Clone repository again
git clone https://github.com/prakashkonangi543/vervium-cloudai.git

# Enter directory
cd vervium-cloudai

# Verify files are there
ls -la

# Build new image
docker build -t vervium-cloudai:latest .

# Run container
docker run -d --name vervium-cloudai -p 8080:8080 vervium-cloudai:latest
```

---

## Complete Cleanup Script

```bash
#!/bin/bash

echo "🧹 Cleaning up old Vervium CloudAI..."

# Stop and remove container
echo "Stopping container..."
docker stop vervium-cloudai 2>/dev/null || true
docker rm vervium-cloudai 2>/dev/null || true

# Remove image
echo "Removing image..."
docker rmi vervium-cloudai:latest 2>/dev/null || true

# Remove folder
echo "Removing folder..."
cd ~
rm -rf vervium-cloudai

echo "✅ Cleanup complete!"
echo ""
echo "To start fresh, run:"
echo "git clone https://github.com/prakashkonangi543/vervium-cloudai.git"
echo "cd vervium-cloudai"
```

---

## One-Liner Cleanup

```bash
# Complete cleanup in one command
docker stop vervium-cloudai 2>/dev/null; docker rm vervium-cloudai 2>/dev/null; docker rmi vervium-cloudai:latest 2>/dev/null; cd ~ && rm -rf vervium-cloudai && git clone https://github.com/prakashkonangi543/vervium-cloudai.git && cd vervium-cloudai
```

---

## Troubleshooting

### "Container is still running"

```bash
# Force stop and remove
docker rm -f vervium-cloudai
```

### "Image is being used"

```bash
# Stop all containers using the image
docker ps -a | grep vervium-cloudai | awk '{print $1}' | xargs docker rm -f

# Then remove image
docker rmi -f vervium-cloudai:latest
```

### "Permission denied" when removing folder

```bash
# Check folder ownership
ls -la ~ | grep vervium

# Remove with sudo if needed (use carefully)
sudo rm -rf ~/vervium-cloudai
```

### "Directory not empty"

```bash
# Force remove everything
rm -rf vervium-cloudai

# Or remove contents first, then directory
rm -rf vervium-cloudai/*
rm -rf vervium-cloudai/.*
rmdir vervium-cloudai
```

---

## Clean Docker System

### Remove All Stopped Containers

```bash
docker container prune
```

### Remove All Unused Images

```bash
docker image prune -a
```

### Remove Everything (Use with Caution!)

```bash
# Remove all stopped containers
docker container prune -f

# Remove all unused images
docker image prune -a -f

# Remove all unused volumes
docker volume prune -f

# Remove all unused networks
docker network prune -f

# Or all at once
docker system prune -a -f
```

---

## Verify Cleanup

```bash
# Check containers
docker ps -a | grep vervium
# Should return nothing

# Check images
docker images | grep vervium
# Should return nothing

# Check folder
ls -la ~ | grep vervium
# Should return nothing

# Check disk space freed
docker system df
```

---

## Fresh Start Checklist

- [ ] Container stopped
- [ ] Container removed
- [ ] Image removed
- [ ] Folder deleted
- [ ] Repository cloned fresh
- [ ] In correct directory
- [ ] Ready to build

---

## Common Scenarios

### Scenario 1: Just Update Code

```bash
# If you just want latest code
cd ~/vervium-cloudai
git pull origin main

# Rebuild image
docker build -t vervium-cloudai:latest .

# Restart container
docker stop vervium-cloudai
docker rm vervium-cloudai
docker run -d --name vervium-cloudai -p 8080:8080 vervium-cloudai:latest
```

### Scenario 2: Complete Fresh Start

```bash
# Remove everything
docker rm -f vervium-cloudai
docker rmi -f vervium-cloudai:latest
cd ~ && rm -rf vervium-cloudai

# Start fresh
git clone https://github.com/prakashkonangi543/vervium-cloudai.git
cd vervium-cloudai
docker build -t vervium-cloudai:latest .
docker run -d --name vervium-cloudai -p 8080:8080 vervium-cloudai:latest
```

### Scenario 3: Keep Folder, Rebuild Docker

```bash
# Update code
cd ~/vervium-cloudai
git pull origin main

# Remove old container and image
docker rm -f vervium-cloudai
docker rmi -f vervium-cloudai:latest

# Rebuild
docker build -t vervium-cloudai:latest .
docker run -d --name vervium-cloudai -p 8080:8080 vervium-cloudai:latest
```

---

## Safe Cleanup (Interactive)

```bash
# Ask before each step
read -p "Stop container? (y/n) " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    docker stop vervium-cloudai
fi

read -p "Remove container? (y/n) " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    docker rm vervium-cloudai
fi

read -p "Remove image? (y/n) " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    docker rmi vervium-cloudai:latest
fi

read -p "Remove folder? (y/n) " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    cd ~ && rm -rf vervium-cloudai
fi
```

---

## Quick Reference

| Task | Command |
|------|---------|
| Stop container | `docker stop vervium-cloudai` |
| Remove container | `docker rm vervium-cloudai` |
| Force remove | `docker rm -f vervium-cloudai` |
| Remove image | `docker rmi vervium-cloudai:latest` |
| Remove folder | `rm -rf ~/vervium-cloudai` |
| List containers | `docker ps -a` |
| List images | `docker images` |
| Clean all | `docker system prune -a -f` |

---

## Best Practices

1. **Always stop** before removing
2. **Check what's running** with `docker ps`
3. **Backup important data** before cleanup
4. **Use -f flag carefully** (force removes without confirmation)
5. **Verify cleanup** before rebuilding

---

## Recovery

### If You Deleted Too Much

```bash
# Just clone again
cd ~
git clone https://github.com/prakashkonangi543/vervium-cloudai.git
cd vervium-cloudai
```

### If Docker Won't Remove

```bash
# Restart Docker daemon
sudo systemctl restart docker  # Linux
# Or restart Docker Desktop (Mac/Windows)

# Then try again
docker rm -f vervium-cloudai
```

---

**Most Common Use Case:**

```bash
# Quick cleanup and fresh start
docker rm -f vervium-cloudai; docker rmi -f vervium-cloudai:latest; cd ~ && rm -rf vervium-cloudai && git clone https://github.com/prakashkonangi543/vervium-cloudai.git && cd vervium-cloudai && docker build -t vervium-cloudai:latest . && docker run -d --name vervium-cloudai -p 8080:8080 vervium-cloudai:latest
```

This command:
1. ✅ Removes container (force)
2. ✅ Removes image (force)
3. ✅ Removes folder
4. ✅ Clones fresh copy
5. ✅ Builds new image
6. ✅ Runs new container

**Time:** ~3-4 minutes total
