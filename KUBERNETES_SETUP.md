# Kubernetes Setup Guide - Vervium CloudAI

Complete setup guide to get Kubernetes running on your Mac.

## Choose Your Kubernetes Option

### Option 1: Docker Desktop (Recommended - Easiest)

**Pros:** Simple, integrated, no extra install
**Cons:** Uses more resources

#### Steps:

1. **Open Docker Desktop** (already installed ✅)

2. **Enable Kubernetes:**
   - Click Docker icon in menu bar
   - Select "Settings" or "Preferences"
   - Click "Kubernetes" tab
   - Check ☑️ "Enable Kubernetes"
   - Click "Apply & Restart"

3. **Wait for startup** (2-5 minutes)
   - Look for green indicators: Docker & Kubernetes

4. **Verify installation:**
   ```bash
   kubectl version --client
   kubectl cluster-info
   kubectl get nodes
   ```

   Expected output:
   ```
   NAME             STATUS   ROLES           AGE   VERSION
   docker-desktop   Ready    control-plane   1m    v1.28.x
   ```

5. **You're ready!** Go to [Deploy Section](#deploy-vervium-cloudai)

---

### Option 2: Minikube (Alternative)

**Pros:** Lightweight, good for learning
**Cons:** Extra installation

#### Steps:

1. **Install kubectl:**
   ```bash
   brew install kubectl
   ```

2. **Install Minikube:**
   ```bash
   brew install minikube
   ```

3. **Start Minikube:**
   ```bash
   minikube start
   ```

4. **Verify:**
   ```bash
   kubectl get nodes
   minikube status
   ```

5. **You're ready!** Go to [Deploy Section](#deploy-vervium-cloudai)

---

## Deploy Vervium CloudAI

Once Kubernetes is running, follow these steps:

### Step 1: Verify Prerequisites

```bash
# Check Kubernetes is running
kubectl get nodes

# Check Docker image exists
docker images | grep vervium-cloudai

# If image doesn't exist:
cd /Users/prakash/learning/tutorial
docker build -t vervium-cloudai:latest .
```

### Step 2: Deploy to Kubernetes

**For Docker Desktop:**
```bash
cd /Users/prakash/learning/tutorial

# Deploy all resources
kubectl apply -f k8s/

# Wait for pods
kubectl wait --for=condition=available --timeout=300s deployment/vervium-cloudai

# Check status
kubectl get all -l app=vervium-cloudai
```

**For Minikube:**
```bash
cd /Users/prakash/learning/tutorial

# Load image into Minikube first!
minikube image load vervium-cloudai:latest

# Deploy all resources
kubectl apply -f k8s/

# Wait for pods
kubectl wait --for=condition=available --timeout=300s deployment/vervium-cloudai

# Check status
kubectl get all -l app=vervium-cloudai
```

### Step 3: Access the Application

**Docker Desktop:**
```bash
# Access via NodePort 30080
curl http://localhost:30080/api/health

# Should return:
# {"status":"healthy","timestamp":"...","service":"Vervium CloudAI"}
```

**Minikube:**
```bash
# Get service URL
minikube service vervium-cloudai-service --url

# Copy the URL and test
curl <URL>/api/health

# Or open in browser
minikube service vervium-cloudai-service
```

### Step 4: Test All Endpoints

**Docker Desktop:**
```bash
BASE_URL="http://localhost:30080"

# Health check
curl $BASE_URL/api/health

# Analyze text
curl -X POST $BASE_URL/api/analyze \
  -H "Content-Type: application/json" \
  -d '{"text":"Kubernetes is awesome!"}'

# Prediction
curl -X POST $BASE_URL/api/predict \
  -H "Content-Type: application/json" \
  -d '{"input":"test data"}'
```

**Minikube:**
```bash
BASE_URL=$(minikube service vervium-cloudai-service --url)

# Health check
curl $BASE_URL/api/health

# Analyze text
curl -X POST $BASE_URL/api/analyze \
  -H "Content-Type: application/json" \
  -d '{"text":"Kubernetes is awesome!"}'

# Prediction
curl -X POST $BASE_URL/api/predict \
  -H "Content-Type: application/json" \
  -d '{"input":"test data"}'
```

---

## Automated Deployment (Easiest!)

Use our automated script:

```bash
cd /Users/prakash/learning/tutorial
./deploy-k8s.sh
```

This will:
- ✅ Check if kubectl is installed
- ✅ Check if cluster is running
- ✅ Build/load Docker image
- ✅ Deploy all resources
- ✅ Wait for readiness
- ✅ Show access URL

---

## Verification Checklist

```bash
# 1. Kubernetes running?
kubectl get nodes
# Should show 1 node Ready

# 2. Pods running?
kubectl get pods -l app=vervium-cloudai
# Should show 3/3 pods Running

# 3. Service available?
kubectl get service vervium-cloudai-service
# Should show NodePort 30080

# 4. App responding?
curl http://localhost:30080/api/health  # Docker Desktop
# OR
curl $(minikube service vervium-cloudai-service --url)/api/health  # Minikube
# Should return JSON with "status":"healthy"
```

---

## Troubleshooting

### Issue: kubectl not found

**Solution:**
```bash
# Install kubectl
brew install kubectl

# Verify
kubectl version --client
```

### Issue: "No cluster running"

**Docker Desktop:**
1. Open Docker Desktop
2. Settings → Kubernetes → Enable Kubernetes
3. Wait for green indicator

**Minikube:**
```bash
minikube start
```

### Issue: Pods stuck in "ImagePullBackOff"

**Solution for Minikube:**
```bash
# Load image into Minikube
minikube image load vervium-cloudai:latest

# Verify image loaded
minikube image ls | grep vervium-cloudai

# Restart deployment
kubectl rollout restart deployment/vervium-cloudai
```

**Solution for Docker Desktop:**
```bash
# Rebuild image
docker build -t vervium-cloudai:latest .

# Restart deployment
kubectl rollout restart deployment/vervium-cloudai
```

### Issue: Can't access service

**Docker Desktop:**
```bash
# Try port-forward instead
kubectl port-forward service/vervium-cloudai-service 8080:8080

# Then access at http://localhost:8080
curl http://localhost:8080/api/health
```

**Minikube:**
```bash
# Get correct URL
minikube service vervium-cloudai-service --url

# Or use tunnel
minikube tunnel  # In separate terminal
```

### Issue: Pods not starting

```bash
# Check pod status
kubectl get pods -l app=vervium-cloudai

# Describe pod for details
kubectl describe pod <pod-name>

# Check logs
kubectl logs <pod-name>

# Common fixes:
# 1. Check if image exists: docker images | grep vervium
# 2. Load into Minikube: minikube image load vervium-cloudai:latest
# 3. Check resources: kubectl describe node
```

---

## Quick Commands Reference

```bash
# Status
kubectl get all -l app=vervium-cloudai

# Logs
kubectl logs -l app=vervium-cloudai --tail=50 -f

# Access (Docker Desktop)
curl http://localhost:30080/api/health

# Access (Minikube)
minikube service vervium-cloudai-service --url

# Scale
kubectl scale deployment vervium-cloudai --replicas=5

# Update
kubectl rollout restart deployment/vervium-cloudai

# Delete
kubectl delete -f k8s/
```

---

## What Gets Deployed?

```
Kubernetes Cluster
├── Deployment (vervium-cloudai)
│   ├── Pod 1 (vervium-cloudai-xxx-aaa)
│   ├── Pod 2 (vervium-cloudai-xxx-bbb)
│   └── Pod 3 (vervium-cloudai-xxx-ccc)
├── Service (vervium-cloudai-service)
│   └── NodePort: 30080 → Pod Port: 8080
├── ConfigMap (vervium-cloudai-config)
└── Secret (vervium-cloudai-secret)
```

**Resources:**
- **3 Pods** running your Flask app
- **1 Service** load-balancing traffic
- **NodePort 30080** for external access
- **Health checks** every 30 seconds

---

## Next Steps After Deployment

1. ✅ **Verify deployment** - All pods running
2. 🧪 **Test endpoints** - All 3 APIs working
3. 📊 **View logs** - `kubectl logs -l app=vervium-cloudai -f`
4. 📈 **Scale up** - `kubectl scale deployment vervium-cloudai --replicas=5`
5. 🔄 **Rolling update** - Make changes and redeploy

---

## Additional Resources

- **Quick Start:** [KUBERNETES_QUICK_START.md](KUBERNETES_QUICK_START.md)
- **Full Guide:** [KUBERNETES_DEPLOYMENT.md](KUBERNETES_DEPLOYMENT.md)
- **K8s Commands:** [k8s-commands.sh](k8s-commands.sh)
- **Cleanup:** [cleanup-k8s.sh](cleanup-k8s.sh)

---

## Setup Comparison

| Feature | Docker Desktop | Minikube |
|---------|----------------|----------|
| Installation | Already installed | Need to install |
| Setup Time | 5 minutes | 10 minutes |
| Resource Usage | Medium | Low |
| Ease of Use | ⭐⭐⭐⭐⭐ | ⭐⭐⭐⭐ |
| Access Method | localhost:30080 | minikube service URL |
| **Recommendation** | **Best for Mac** | Good alternative |

---

## Complete Setup Script

Save this as `setup-kubernetes.sh`:

```bash
#!/bin/bash
echo "🚀 Vervium CloudAI - Kubernetes Setup"
echo ""

# Check if kubectl exists
if ! command -v kubectl &> /dev/null; then
    echo "❌ kubectl not found"
    echo "Installing kubectl..."
    brew install kubectl
fi

# Check if cluster is accessible
if ! kubectl cluster-info &> /dev/null; then
    echo "⚠️  No Kubernetes cluster found"
    echo ""
    echo "Choose setup method:"
    echo "1) Docker Desktop (Recommended)"
    echo "2) Minikube"
    read -p "Enter choice (1 or 2): " choice
    
    if [ "$choice" = "1" ]; then
        echo ""
        echo "📝 Enable Kubernetes in Docker Desktop:"
        echo "1. Open Docker Desktop"
        echo "2. Settings → Kubernetes"
        echo "3. Check 'Enable Kubernetes'"
        echo "4. Click 'Apply & Restart'"
        echo ""
        echo "Press Enter when done..."
        read
    else
        echo "Installing Minikube..."
        brew install minikube
        echo "Starting Minikube..."
        minikube start
    fi
fi

# Verify cluster
echo "✅ Verifying Kubernetes..."
kubectl get nodes

# Build and deploy
echo ""
echo "🏗️  Building and deploying application..."
cd /Users/prakash/learning/tutorial
docker build -t vervium-cloudai:latest .

if kubectl config current-context | grep -q "minikube"; then
    minikube image load vervium-cloudai:latest
fi

kubectl apply -f k8s/
kubectl wait --for=condition=available --timeout=300s deployment/vervium-cloudai

echo ""
echo "✅ Deployment complete!"
echo ""
kubectl get all -l app=vervium-cloudai
```

Run with:
```bash
chmod +x setup-kubernetes.sh
./setup-kubernetes.sh
```

---

**Ready to deploy?** Choose your Kubernetes option and follow the steps above! 🚀
