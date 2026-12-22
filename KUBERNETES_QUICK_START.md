# Vervium CloudAI - Kubernetes Quick Start

Deploy Vervium CloudAI to your local Kubernetes cluster in 5 minutes.

## Prerequisites

Choose **ONE** local Kubernetes option:

### Option 1: Docker Desktop (Easiest - Recommended for Mac)
1. Open Docker Desktop
2. Settings → Kubernetes → Enable Kubernetes
3. Wait for Kubernetes to start (green indicator)

### Option 2: Minikube
```bash
# Install Minikube
brew install minikube

# Start Minikube
minikube start

# Verify
kubectl get nodes
```

---

## Quick Deploy (3 Steps)

### Step 1: Build Docker Image (Already Done ✅)
```bash
# Verify image exists
docker images | grep vervium-cloudai
```

If not found:
```bash
docker build -t vervium-cloudai:latest .
```

### Step 2: Deploy to Kubernetes

**For Docker Desktop:**
```bash
# Deploy all resources
kubectl apply -f k8s/

# Wait for pods to be ready
kubectl wait --for=condition=available --timeout=300s deployment/vervium-cloudai

# Get service port
kubectl get service vervium-cloudai-service
```

**For Minikube:**
```bash
# Load image into Minikube first
minikube image load vervium-cloudai:latest

# Deploy all resources
kubectl apply -f k8s/

# Wait for pods to be ready
kubectl wait --for=condition=available --timeout=300s deployment/vervium-cloudai

# Get service URL
minikube service vervium-cloudai-service --url
```

### Step 3: Test the Application

**Docker Desktop:**
```bash
# Service runs on NodePort 30080
curl http://localhost:30080/api/health

# Test analyze endpoint
curl -X POST http://localhost:30080/api/analyze \
  -H "Content-Type: application/json" \
  -d '{"text":"Hello Kubernetes!"}'
```

**Minikube:**
```bash
# Get URL first
export SERVICE_URL=$(minikube service vervium-cloudai-service --url)

# Test health
curl $SERVICE_URL/api/health

# Test analyze endpoint
curl -X POST $SERVICE_URL/api/analyze \
  -H "Content-Type: application/json" \
  -d '{"text":"Hello Kubernetes!"}'
```

---

## Automated Deployment Script

Use our deployment script:

```bash
./deploy-k8s.sh
```

This will:
- ✅ Check prerequisites
- ✅ Build/load Docker image
- ✅ Deploy all Kubernetes resources
- ✅ Wait for readiness
- ✅ Show access information

---

## Verify Deployment

```bash
# Check all resources
kubectl get all -l app=vervium-cloudai

# Check pods (should show 3 running)
kubectl get pods -l app=vervium-cloudai

# Check deployment
kubectl get deployment vervium-cloudai

# Check service
kubectl get service vervium-cloudai-service

# View logs
kubectl logs -l app=vervium-cloudai --tail=50
```

Expected output:
```
NAME                                READY   STATUS    RESTARTS   AGE
pod/vervium-cloudai-xxxxxxxxx-xxxxx   1/1     Running   0          2m

NAME                              TYPE       CLUSTER-IP      EXTERNAL-IP   PORT(S)          AGE
service/vervium-cloudai-service   NodePort   10.96.xxx.xxx   <none>        8080:30080/TCP   2m

NAME                              READY   UP-TO-DATE   AVAILABLE   AGE
deployment.apps/vervium-cloudai   3/3     3            3           2m
```

---

## Access the Application

### Method 1: NodePort (Default)

**Docker Desktop:**
```bash
# Access at http://localhost:30080
open http://localhost:30080/api/health
```

**Minikube:**
```bash
# Get service URL
minikube service vervium-cloudai-service --url

# Or open in browser
minikube service vervium-cloudai-service
```

### Method 2: Port Forwarding

```bash
# Forward local port 8080 to service
kubectl port-forward service/vervium-cloudai-service 8080:8080

# Access at http://localhost:8080
curl http://localhost:8080/api/health
```

### Method 3: Minikube Tunnel (Minikube only)

```bash
# Start tunnel (requires sudo)
minikube tunnel

# Access via ClusterIP
kubectl get service vervium-cloudai-service
```

---

## Test All Endpoints

```bash
# Set base URL
# Docker Desktop:
export BASE_URL="http://localhost:30080"
# Minikube:
export BASE_URL=$(minikube service vervium-cloudai-service --url)

# 1. Health check
curl $BASE_URL/api/health

# 2. Analyze text
curl -X POST $BASE_URL/api/analyze \
  -H "Content-Type: application/json" \
  -d '{"text":"Kubernetes deployment successful!"}'

# 3. Make prediction
curl -X POST $BASE_URL/api/predict \
  -H "Content-Type: application/json" \
  -d '{"input":"test data"}'
```

---

## Scaling

```bash
# Scale to 5 pods
kubectl scale deployment vervium-cloudai --replicas=5

# Verify
kubectl get pods -l app=vervium-cloudai

# Scale back to 3
kubectl scale deployment vervium-cloudai --replicas=3
```

---

## View Logs and Debug

```bash
# View logs from all pods
kubectl logs -l app=vervium-cloudai --tail=100

# Follow logs in real-time
kubectl logs -l app=vervium-cloudai -f

# Get specific pod logs
kubectl get pods -l app=vervium-cloudai
kubectl logs <pod-name>

# Describe deployment
kubectl describe deployment vervium-cloudai

# Check events
kubectl get events --sort-by=.metadata.creationTimestamp
```

---

## Common Issues & Solutions

### Issue 1: Image Not Found (Minikube)
```bash
# Solution: Load image into Minikube
minikube image load vervium-cloudai:latest

# Verify
minikube image ls | grep vervium-cloudai

# Restart pods
kubectl rollout restart deployment/vervium-cloudai
```

### Issue 2: Pods Not Starting
```bash
# Check pod status
kubectl get pods -l app=vervium-cloudai
kubectl describe pod <pod-name>

# Check logs
kubectl logs <pod-name>

# Common fixes:
# - Set imagePullPolicy: IfNotPresent in deployment.yaml
# - Verify Docker image exists locally
# - Check resource limits
```

### Issue 3: Can't Access Service
```bash
# Verify service is running
kubectl get service vervium-cloudai-service

# Check endpoints
kubectl get endpoints vervium-cloudai-service

# For Minikube, use service URL:
minikube service vervium-cloudai-service --url

# Or use port-forward:
kubectl port-forward service/vervium-cloudai-service 8080:8080
```

### Issue 4: Kubernetes Not Running
```bash
# Docker Desktop: Restart Kubernetes
# Settings → Kubernetes → Reset Kubernetes Cluster

# Minikube: Restart cluster
minikube stop
minikube start
```

---

## Update Application

```bash
# Method 1: Rebuild and redeploy
docker build -t vervium-cloudai:latest .
minikube image load vervium-cloudai:latest  # Minikube only
kubectl rollout restart deployment/vervium-cloudai

# Method 2: Update image version
docker build -t vervium-cloudai:v2 .
kubectl set image deployment/vervium-cloudai vervium-cloudai=vervium-cloudai:v2

# Monitor rollout
kubectl rollout status deployment/vervium-cloudai
```

---

## Cleanup

### Remove Application
```bash
# Delete all resources
kubectl delete -f k8s/

# Or use cleanup script
./cleanup-k8s.sh

# Verify deletion
kubectl get all -l app=vervium-cloudai
```

### Stop Kubernetes

**Docker Desktop:**
- Settings → Kubernetes → Disable Kubernetes

**Minikube:**
```bash
# Stop (preserves cluster)
minikube stop

# Delete (removes everything)
minikube delete
```

---

## Architecture in Kubernetes

```
┌─────────────────────────────────────┐
│   Service: vervium-cloudai-service  │
│   Type: NodePort                    │
│   Port: 8080 → NodePort: 30080      │
└──────────────┬──────────────────────┘
               │
               │ Load Balances
               ▼
┌───────────────────────────────────────┐
│   Deployment: vervium-cloudai         │
│   Replicas: 3                         │
│                                       │
│  ┌─────────┐ ┌─────────┐ ┌─────────┐│
│  │ Pod 1   │ │ Pod 2   │ │ Pod 3   ││
│  │ :8080   │ │ :8080   │ │ :8080   ││
│  └─────────┘ └─────────┘ └─────────┘│
└───────────────────────────────────────┘
```

**Features:**
- **3 replicas** for high availability
- **Health checks** every 30 seconds
- **Rolling updates** with zero downtime
- **Resource limits** to prevent overuse
- **NodePort** for external access

---

## What's Deployed?

| Resource | Description | Purpose |
|----------|-------------|---------|
| **Deployment** | 3 replicas of app | Run application pods |
| **Service** | NodePort 30080 | Expose app externally |
| **ConfigMap** | App configuration | Store config data |
| **Secret** | Secret key | Store sensitive data |

---

## Next Steps

1. ✅ **Deploy to local cluster** (you are here)
2. 📊 **Monitor with logs**: `kubectl logs -l app=vervium-cloudai -f`
3. 🔄 **Scale as needed**: `kubectl scale deployment vervium-cloudai --replicas=5`
4. 🚀 **Deploy to cloud**: AWS EKS, Google GKE, Azure AKS

---

## Useful Commands

```bash
# Status
kubectl get all -l app=vervium-cloudai

# Logs
kubectl logs -l app=vervium-cloudai --tail=100 -f

# Scale
kubectl scale deployment vervium-cloudai --replicas=5

# Access
# Docker Desktop: http://localhost:30080
# Minikube: minikube service vervium-cloudai-service --url

# Update
kubectl rollout restart deployment/vervium-cloudai

# Cleanup
kubectl delete -f k8s/
```

---

## Documentation

- **Full Guide**: [KUBERNETES_DEPLOYMENT.md](KUBERNETES_DEPLOYMENT.md)
- **K8s Commands**: [k8s-commands.sh](k8s-commands.sh)
- **Docker Guide**: [DOCKER_DEPLOYMENT.md](DOCKER_DEPLOYMENT.md)

---

**GitHub Repository:** https://github.com/prakashkonangi543/vervium-cloudai

**Need Help?** Check deployment status:
```bash
kubectl get all -l app=vervium-cloudai
kubectl logs -l app=vervium-cloudai --tail=50
```
