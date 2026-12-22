# Vervium CloudAI - Kubernetes Deployment Guide

Complete guide to deploy Vervium CloudAI application on a local Kubernetes cluster.

## Table of Contents
1. [Prerequisites](#prerequisites)
2. [Quick Start](#quick-start)
3. [Manual Deployment](#manual-deployment)
4. [Architecture Overview](#architecture-overview)
5. [Configuration](#configuration)
6. [Scaling and High Availability](#scaling-and-high-availability)
7. [Monitoring and Troubleshooting](#monitoring-and-troubleshooting)
8. [Cleanup](#cleanup)

---

## Prerequisites

### Required Tools
- **kubectl**: Kubernetes command-line tool
- **Docker**: For building container images
- **Local Kubernetes cluster** (choose one):
  - **Minikube** (recommended for learning)
  - **Docker Desktop** with Kubernetes enabled
  - **kind** (Kubernetes in Docker)
  - **k3s** (lightweight Kubernetes)

### Installation Commands

**Install kubectl (macOS):**
```bash
brew install kubectl
```

**Install Minikube (macOS):**
```bash
brew install minikube
minikube start
```

**Or enable Docker Desktop Kubernetes:**
1. Open Docker Desktop
2. Go to Settings → Kubernetes
3. Check "Enable Kubernetes"
4. Click "Apply & Restart"

### Verify Installation
```bash
kubectl version --client
kubectl cluster-info
kubectl get nodes
```

---

## Quick Start

### Option 1: Automated Deployment (Recommended)

```bash
# 1. Clone repository (if not already cloned)
git clone https://github.com/prakashkonangi543/vervium-cloudai.git
cd vervium-cloudai

# 2. Run deployment script
./deploy-k8s.sh
```

The script will:
- ✅ Check prerequisites
- ✅ Build Docker image (if needed)
- ✅ Load image into cluster
- ✅ Deploy all Kubernetes resources
- ✅ Wait for pods to be ready
- ✅ Display access information

### Option 2: Quick Manual Deployment

```bash
# 1. Build Docker image
docker build -t vervium-cloudai:latest .

# 2. Load into Minikube (skip for Docker Desktop)
minikube image load vervium-cloudai:latest

# 3. Deploy all resources
kubectl apply -f k8s/

# 4. Wait for deployment
kubectl wait --for=condition=available --timeout=300s deployment/vervium-cloudai

# 5. Get service URL
# For Minikube:
minikube service vervium-cloudai-service --url

# For Docker Desktop:
kubectl get service vervium-cloudai-service
# Access at http://localhost:<NODE_PORT>
```

---

## Manual Deployment

### Step 1: Build and Load Docker Image

```bash
# Build the Docker image
docker build -t vervium-cloudai:latest .

# Verify image
docker images | grep vervium-cloudai
```

**For Minikube only:**
```bash
# Load image into Minikube
minikube image load vervium-cloudai:latest

# Verify image in Minikube
minikube image ls | grep vervium-cloudai
```

### Step 2: Deploy Kubernetes Resources

Deploy in this order:

```bash
# 1. ConfigMap (application configuration)
kubectl apply -f k8s/configmap.yaml

# 2. Secret (sensitive data)
kubectl apply -f k8s/secret.yaml

# 3. Deployment (application pods)
kubectl apply -f k8s/deployment.yaml

# 4. Service (network access)
kubectl apply -f k8s/service.yaml

# 5. Ingress (optional - requires ingress controller)
kubectl apply -f k8s/ingress.yaml

# 6. HPA (optional - requires metrics server)
kubectl apply -f k8s/hpa.yaml
```

**Or deploy all at once:**
```bash
kubectl apply -f k8s/
```

### Step 3: Verify Deployment

```bash
# Check deployment status
kubectl get deployments
kubectl get pods -l app=vervium-cloudai
kubectl get services

# View detailed status
kubectl describe deployment vervium-cloudai
kubectl describe service vervium-cloudai-service

# Check pod logs
kubectl logs -l app=vervium-cloudai --tail=50
```

### Step 4: Access the Application

**For Minikube:**
```bash
# Get service URL
minikube service vervium-cloudai-service --url

# Or open in browser
minikube service vervium-cloudai-service
```

**For Docker Desktop:**
```bash
# Get NodePort
kubectl get service vervium-cloudai-service

# Access at http://localhost:<NODE_PORT>
# NodePort is in the 30000-32767 range
```

**Using Port Forwarding (any cluster):**
```bash
# Forward local port 8080 to service
kubectl port-forward service/vervium-cloudai-service 8080:8080

# Access at http://localhost:8080
```

### Step 5: Test the Application

```bash
# Health check
curl http://localhost:8080/api/health

# Test analyze endpoint
curl -X POST http://localhost:8080/api/analyze \
  -H "Content-Type: application/json" \
  -d '{"text":"Hello Kubernetes!"}'

# Test predict endpoint
curl -X POST http://localhost:8080/api/predict \
  -H "Content-Type: application/json" \
  -d '{"input":"sample data"}'
```

---

## Architecture Overview

### Kubernetes Resources

```
┌─────────────────────────────────────────────┐
│          Ingress (Optional)                 │
│     vervium-cloudai.local                   │
└──────────────────┬──────────────────────────┘
                   │
┌──────────────────▼──────────────────────────┐
│          Service (NodePort)                 │
│   vervium-cloudai-service:8080              │
│          NodePort: 30080                    │
└──────────────────┬──────────────────────────┘
                   │
┌──────────────────▼──────────────────────────┐
│         Deployment (3 replicas)             │
│          vervium-cloudai                    │
│                                             │
│  ┌─────────┐  ┌─────────┐  ┌─────────┐    │
│  │  Pod 1  │  │  Pod 2  │  │  Pod 3  │    │
│  │ :8080   │  │ :8080   │  │ :8080   │    │
│  └─────────┘  └─────────┘  └─────────┘    │
└─────────────────────────────────────────────┘
         │                 │
┌────────▼─────┐  ┌───────▼──────────────────┐
│  ConfigMap   │  │       Secret             │
│  (Config)    │  │   (SECRET_KEY)           │
└──────────────┘  └──────────────────────────┘
```

### Resource Descriptions

1. **Deployment** (`deployment.yaml`):
   - Manages 3 replicas of the app
   - Uses `vervium-cloudai:latest` image
   - Health checks every 30s
   - Resource limits: 256Mi memory, 500m CPU

2. **Service** (`service.yaml`):
   - Type: NodePort (accessible from outside cluster)
   - Port: 8080 → NodePort: 30080
   - Load balances across all pods

3. **ConfigMap** (`configmap.yaml`):
   - Stores non-sensitive configuration
   - Application settings

4. **Secret** (`secret.yaml`):
   - Stores sensitive data (SECRET_KEY)
   - Base64 encoded

5. **Ingress** (`ingress.yaml`) - Optional:
   - Provides HTTP routing
   - Requires ingress controller

6. **HPA** (`hpa.yaml`) - Optional:
   - Auto-scales pods (2-10 replicas)
   - Based on CPU/memory usage
   - Requires metrics server

---

## Configuration

### Environment Variables

Edit `k8s/deployment.yaml`:

```yaml
env:
- name: PORT
  value: "8080"
- name: FLASK_APP
  value: "app.py"
- name: SECRET_KEY
  valueFrom:
    secretKeyRef:
      name: vervium-cloudai-secret
      key: secret-key
```

### Update Secret

```bash
# Method 1: Edit directly
kubectl edit secret vervium-cloudai-secret

# Method 2: Delete and recreate
kubectl delete secret vervium-cloudai-secret
kubectl create secret generic vervium-cloudai-secret \
  --from-literal=secret-key='your-new-secret-key'

# Method 3: Update from file
kubectl apply -f k8s/secret.yaml
```

### Update ConfigMap

```bash
# Edit ConfigMap
kubectl edit configmap vervium-cloudai-config

# Or apply changes from file
kubectl apply -f k8s/configmap.yaml

# Restart pods to pick up changes
kubectl rollout restart deployment/vervium-cloudai
```

### Resource Limits

Edit `k8s/deployment.yaml`:

```yaml
resources:
  requests:
    memory: "128Mi"
    cpu: "100m"
  limits:
    memory: "512Mi"  # Increased
    cpu: "1000m"     # Increased
```

Apply changes:
```bash
kubectl apply -f k8s/deployment.yaml
```

---

## Scaling and High Availability

### Manual Scaling

```bash
# Scale to 5 replicas
kubectl scale deployment vervium-cloudai --replicas=5

# Verify scaling
kubectl get pods -l app=vervium-cloudai

# Check replica count
kubectl get deployment vervium-cloudai
```

### Auto-Scaling (HPA)

**Prerequisites:**
```bash
# Install metrics server (for Minikube)
minikube addons enable metrics-server

# Verify metrics server
kubectl top nodes
kubectl top pods
```

**Deploy HPA:**
```bash
kubectl apply -f k8s/hpa.yaml

# View HPA status
kubectl get hpa
kubectl describe hpa vervium-cloudai-hpa

# Watch auto-scaling in action
kubectl get hpa -w
```

**HPA Configuration:**
- Min replicas: 2
- Max replicas: 10
- Target CPU: 70%
- Target Memory: 80%

### Rolling Updates

```bash
# Update image version
kubectl set image deployment/vervium-cloudai \
  vervium-cloudai=vervium-cloudai:v2

# Monitor rollout
kubectl rollout status deployment/vervium-cloudai

# View rollout history
kubectl rollout history deployment/vervium-cloudai

# Rollback if needed
kubectl rollout undo deployment/vervium-cloudai
```

### Zero-Downtime Updates

The deployment is configured for rolling updates:

```yaml
strategy:
  type: RollingUpdate
  rollingUpdate:
    maxSurge: 1        # 1 extra pod during update
    maxUnavailable: 0  # No downtime
```

---

## Monitoring and Troubleshooting

### View Logs

```bash
# All pods
kubectl logs -l app=vervium-cloudai --tail=100

# Follow logs in real-time
kubectl logs -l app=vervium-cloudai -f

# Specific pod
kubectl logs <pod-name>

# Previous container (if crashed)
kubectl logs <pod-name> --previous
```

### Check Pod Status

```bash
# List pods
kubectl get pods -l app=vervium-cloudai

# Detailed pod info
kubectl describe pod <pod-name>

# Watch pods in real-time
kubectl get pods -l app=vervium-cloudai -w
```

### Execute Commands in Pod

```bash
# Start interactive shell
kubectl exec -it <pod-name> -- /bin/bash

# Run single command
kubectl exec <pod-name> -- curl http://localhost:8080/api/health

# Check environment variables
kubectl exec <pod-name> -- env
```

### View Events

```bash
# Recent events
kubectl get events --sort-by=.metadata.creationTimestamp

# Events for specific resource
kubectl describe deployment vervium-cloudai
```

### Common Issues

**Issue: Pods not starting**
```bash
# Check pod status
kubectl get pods -l app=vervium-cloudai
kubectl describe pod <pod-name>

# Common causes:
# - Image pull error (imagePullPolicy: IfNotPresent)
# - Resource limits too low
# - Health check failing
```

**Issue: Image not found in Minikube**
```bash
# Reload image into Minikube
minikube image load vervium-cloudai:latest

# Verify image
minikube image ls | grep vervium-cloudai
```

**Issue: Can't access service**
```bash
# Check service
kubectl get service vervium-cloudai-service
kubectl describe service vervium-cloudai-service

# Test from inside cluster
kubectl run test-pod --rm -it --image=curlimages/curl -- \
  curl http://vervium-cloudai-service:8080/api/health

# For Minikube
minikube service vervium-cloudai-service --url
```

### Performance Monitoring

```bash
# Resource usage
kubectl top pods -l app=vervium-cloudai
kubectl top nodes

# View metrics
kubectl get --raw /apis/metrics.k8s.io/v1beta1/pods

# HPA status
kubectl get hpa
```

---

## Cleanup

### Option 1: Automated Cleanup

```bash
./cleanup-k8s.sh
```

### Option 2: Manual Cleanup

```bash
# Delete all resources
kubectl delete -f k8s/

# Or delete individually
kubectl delete deployment vervium-cloudai
kubectl delete service vervium-cloudai-service
kubectl delete configmap vervium-cloudai-config
kubectl delete secret vervium-cloudai-secret
kubectl delete ingress vervium-cloudai-ingress
kubectl delete hpa vervium-cloudai-hpa

# Verify deletion
kubectl get all -l app=vervium-cloudai
```

### Stop Minikube

```bash
# Stop cluster (preserves state)
minikube stop

# Delete cluster (removes everything)
minikube delete
```

### Remove Docker Images

```bash
# Local machine
docker rmi vervium-cloudai:latest

# From Minikube
minikube image rm vervium-cloudai:latest
```

---

## Advanced Topics

### Using Namespaces

```bash
# Create namespace
kubectl create namespace vervium-cloudai

# Deploy to namespace
kubectl apply -f k8s/ -n vervium-cloudai

# Set default namespace
kubectl config set-context --current --namespace=vervium-cloudai
```

### Ingress Setup

**Install NGINX Ingress Controller (Minikube):**
```bash
minikube addons enable ingress

# Verify
kubectl get pods -n ingress-nginx
```

**Update /etc/hosts:**
```bash
echo "$(minikube ip) vervium-cloudai.local" | sudo tee -a /etc/hosts
```

**Access via Ingress:**
```bash
curl http://vervium-cloudai.local/api/health
```

### Persistent Storage

```yaml
# Add to deployment.yaml
volumes:
- name: data-volume
  persistentVolumeClaim:
    claimName: vervium-cloudai-pvc

volumeMounts:
- name: data-volume
  mountPath: /app/data
```

### Multiple Environments

```bash
# Development
kubectl apply -f k8s/ -n development

# Staging
kubectl apply -f k8s/ -n staging

# Production (use separate cluster)
kubectl apply -f k8s/ -n production
```

---

## Quick Reference

### Essential Commands

```bash
# Deploy
kubectl apply -f k8s/

# Status
kubectl get all -l app=vervium-cloudai

# Logs
kubectl logs -l app=vervium-cloudai -f

# Scale
kubectl scale deployment vervium-cloudai --replicas=5

# Update
kubectl set image deployment/vervium-cloudai vervium-cloudai=vervium-cloudai:v2

# Rollback
kubectl rollout undo deployment/vervium-cloudai

# Access
minikube service vervium-cloudai-service  # Minikube
kubectl port-forward svc/vervium-cloudai-service 8080:8080  # Port forward

# Cleanup
kubectl delete -f k8s/
```

---

## Next Steps

1. ✅ **Deploy to local cluster** (you are here)
2. 🔄 **Set up CI/CD pipeline** (GitHub Actions, Jenkins)
3. 🚀 **Deploy to cloud Kubernetes** (GKE, EKS, AKS)
4. 📊 **Add monitoring** (Prometheus, Grafana)
5. 📝 **Implement logging** (ELK Stack, Loki)
6. 🔐 **Enhance security** (Network Policies, RBAC)

---

## Resources

- [Kubernetes Documentation](https://kubernetes.io/docs/)
- [kubectl Cheat Sheet](https://kubernetes.io/docs/reference/kubectl/cheatsheet/)
- [Minikube Documentation](https://minikube.sigs.k8s.io/docs/)
- [Docker Desktop Kubernetes](https://docs.docker.com/desktop/kubernetes/)

---

**Need Help?**
- Check logs: `kubectl logs -l app=vervium-cloudai`
- View events: `kubectl get events`
- Describe resources: `kubectl describe deployment vervium-cloudai`

**GitHub Repository:** https://github.com/prakashkonangi543/vervium-cloudai
