# Setup Kubernetes on Your Mac - Step by Step

## Current Status ✅

- ✅ Minikube installed (v1.39.0)
- ✅ kubectl installed (v1.38.0)
- ✅ macOS 13.7.8 (Ventura, x86_64)
- ❌ No virtualization driver available

## Problem

Minikube needs a virtualization driver to run. You don't have:
- Docker Desktop
- VirtualBox
- QEMU
- Podman

## 🎯 Recommended Solution: Install Docker Desktop

**This is the EASIEST and BEST option for Mac!**

### Why Docker Desktop?

✅ Easiest to install (1 download, 1 drag)
✅ Built-in Kubernetes support
✅ No complex driver setup
✅ Works with both Docker and Minikube
✅ Best integration with macOS
✅ Free for personal use

---

## Option 1: Docker Desktop (Recommended) ⭐

### Step 1: Download Docker Desktop

1. **Visit:** https://www.docker.com/products/docker-desktop/

2. **Click "Download for Mac"**
   - For Intel Mac (your system): Download "Mac with Intel chip"
   - File: Docker.dmg (~500MB)

3. **Install:**
   - Open Docker.dmg
   - Drag Docker icon to Applications folder
   - Open Docker from Applications
   - Follow setup wizard

4. **Start Docker:**
   - Docker icon appears in menu bar
   - Wait for "Docker Desktop is running"

### Step 2: Enable Kubernetes in Docker Desktop

1. Click Docker icon in menu bar
2. Select "Settings" or "Preferences"
3. Click "Kubernetes" tab
4. Check ☑️ "Enable Kubernetes"
5. Click "Apply & Restart"
6. Wait 2-3 minutes for Kubernetes to start

### Step 3: Verify Installation

```bash
# Check Docker
docker --version
docker ps

# Check Kubernetes
kubectl version --client
kubectl cluster-info
kubectl get nodes
```

Expected output:
```
NAME             STATUS   ROLES           AGE   VERSION
docker-desktop   Ready    control-plane   1m    v1.28.x
```

### Step 4: Deploy Vervium CloudAI

```bash
cd /Users/prakash/learning/tutorial
./deploy-k8s.sh
```

### Step 5: Access Your App

```bash
# Access at http://localhost:30080
curl http://localhost:30080/api/health
```

**DONE! ✅ This is the easiest path!**

---

## Option 2: Use Minikube with Docker (After Installing Docker Desktop)

If you install Docker Desktop, you can still use Minikube:

```bash
# Start Minikube with Docker driver
minikube start --driver=docker

# Deploy
cd /Users/prakash/learning/tutorial
./deploy-k8s.sh

# Access
minikube service vervium-cloudai-service
```

---

## Option 3: Install VirtualBox + Minikube (Alternative)

If you don't want Docker Desktop:

### Step 1: Install VirtualBox

1. **Download:** https://www.virtualbox.org/wiki/Downloads
2. Click "macOS / Intel hosts"
3. Install VirtualBox-x.x.x-OSX.dmg
4. Grant security permissions if prompted

### Step 2: Start Minikube with VirtualBox

```bash
minikube start --driver=virtualbox
```

### Step 3: Deploy

```bash
cd /Users/prakash/learning/tutorial
./deploy-k8s.sh
minikube service vervium-cloudai-service
```

---

## Option 4: Install QEMU + Minikube (Advanced)

**NOT RECOMMENDED** - Complex setup, slower performance

### Install QEMU (requires Homebrew)

```bash
# Install Homebrew first
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

# Install QEMU
brew install qemu

# Start Minikube
minikube start --driver=qemu2
```

---

## 📊 Comparison

| Option | Ease | Performance | Recommendation |
|--------|------|-------------|----------------|
| **Docker Desktop** | ⭐⭐⭐⭐⭐ | ⭐⭐⭐⭐⭐ | ✅ **BEST CHOICE** |
| **VirtualBox** | ⭐⭐⭐ | ⭐⭐⭐ | OK alternative |
| **QEMU** | ⭐⭐ | ⭐⭐ | Not recommended |

---

## 🎯 My Recommendation

**Install Docker Desktop** - It's by far the easiest and best option:

1. ✅ One simple download and install
2. ✅ Kubernetes built-in (just enable it)
3. ✅ Works perfectly with your project
4. ✅ No driver issues
5. ✅ Best macOS integration
6. ✅ Free for personal use

**Download here:** https://www.docker.com/products/docker-desktop/

---

## Quick Setup Summary

### Fastest Path (20 minutes):

1. **Download Docker Desktop** (5 min)
   - https://www.docker.com/products/docker-desktop/
   - Choose "Mac with Intel chip"

2. **Install Docker Desktop** (5 min)
   - Drag to Applications
   - Open and follow wizard

3. **Enable Kubernetes** (5 min)
   - Settings → Kubernetes → Enable
   - Wait for green indicator

4. **Deploy Your App** (2 min)
   ```bash
   cd /Users/prakash/learning/tutorial
   ./deploy-k8s.sh
   ```

5. **Access** (1 min)
   ```bash
   curl http://localhost:30080/api/health
   ```

**Total time: ~20 minutes** ⏱️

---

## Troubleshooting

### "Cannot install Docker Desktop"

Try VirtualBox instead:
```bash
# Download from: https://www.virtualbox.org/wiki/Downloads
# Then: minikube start --driver=virtualbox
```

### "Need sudo password"

Some installations require admin password. This is normal for system-level software.

### "Kubernetes not starting in Docker Desktop"

1. Wait 5 minutes (first start is slow)
2. Restart Docker Desktop
3. Check Docker Desktop → Troubleshoot → Reset Kubernetes

---

## What You'll Get

After Docker Desktop + Kubernetes setup:

```
✅ Docker engine running
✅ kubectl command available
✅ Kubernetes cluster running
✅ Ready to deploy Vervium CloudAI
✅ 3 pods with load balancing
✅ Access at http://localhost:30080
```

---

## Need Help?

After installing Docker Desktop, run:

```bash
# Check everything is working
docker --version
kubectl version --client
kubectl get nodes

# If all show output, you're ready!
cd /Users/prakash/learning/tutorial
./deploy-k8s.sh
```

---

**Start here:** https://www.docker.com/products/docker-desktop/

Download → Install → Enable Kubernetes → Deploy! 🚀
