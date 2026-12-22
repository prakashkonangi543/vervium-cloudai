# 🚀 Vervium CloudAI - Kubernetes Deployment

Deploy your Vervium CloudAI application to a local Kubernetes cluster in minutes!

## 📋 What You Need

1. **Docker** ✅ (Already installed)
2. **Kubernetes** - Choose one:
   - **Docker Desktop** (Recommended for Mac) - Enable in Settings
   - **Minikube** - `brew install minikube`

## ⚡ Quick Start (3 Steps)

### Step 1: Enable Kubernetes

**Option A: Docker Desktop (Easiest)**
1. Open Docker Desktop
2. Settings → Kubernetes → ☑️ Enable Kubernetes
3. Apply & Restart
4. Wait for green indicator

**Option B: Minikube**
```bash
brew install kubectl minikube
minikube start
```

### Step 2: Deploy Application

```bash
cd /Users/prakash/learning/tutorial

# Automated deployment
./deploy-k8s.sh
```

**Or manual deployment:**
```bash
# Build image (if not already built)
docker build -t vervium-cloudai:latest .

# For Minikube only: Load image
minikube image load vervium-cloudai:latest

# Deploy to Kubernetes
kubectl apply -f k8s/

# Wait for ready
kubectl wait --for=condition=available --timeout=300s deployment/vervium-cloudai
```

### Step 3: Access & Test

**Docker Desktop:**
```bash
# Access at http://localhost:30080
curl http://localhost:30080/api/health

# Test analyze
curl -X POST http://localhost:30080/api/analyze \
  -H "Content-Type: application/json" \
  -d '{"text":"Hello Kubernetes!"}'
```

**Minikube:**
```bash
# Get service URL
minikube service vervium-cloudai-service --url

# Or open in browser
minikube service vervium-cloudai-service
```

## ✅ Verify Deployment

```bash
# Check all resources
kubectl get all -l app=vervium-cloudai

# Should see:
# - 3 pods running
# - 1 deployment
# - 1 service (NodePort 30080)
```

Expected output:
```
NAME                                   READY   STATUS    RESTARTS   AGE
pod/vervium-cloudai-xxxxxxxxx-xxxxx    1/1     Running   0          2m
pod/vervium-cloudai-xxxxxxxxx-xxxxx    1/1     Running   0          2m
pod/vervium-cloudai-xxxxxxxxx-xxxxx    1/1     Running   0          2m

NAME                              TYPE       CLUSTER-IP      EXTERNAL-IP   PORT(S)          AGE
service/vervium-cloudai-service   NodePort   10.96.xxx.xxx   <none>        8080:30080/TCP   2m

NAME                              READY   UP-TO-DATE   AVAILABLE   AGE
deployment.apps/vervium-cloudai   3/3     3            3           2m
```

## 📚 Documentation

| Guide | Description |
|-------|-------------|
| **[KUBERNETES_SETUP.md](KUBERNETES_SETUP.md)** | Complete setup guide (Docker Desktop & Minikube) |
| **[KUBERNETES_QUICK_START.md](KUBERNETES_QUICK_START.md)** | 5-minute deployment guide |
| **[KUBERNETES_DEPLOYMENT.md](KUBERNETES_DEPLOYMENT.md)** | Full reference with advanced topics |
| **[k8s/](k8s/)** | Kubernetes manifests |

## 🛠️ Common Commands

```bash
# View status
kubectl get all -l app=vervium-cloudai

# View logs
kubectl logs -l app=vervium-cloudai --tail=50 -f

# Scale up/down
kubectl scale deployment vervium-cloudai --replicas=5

# Update application
kubectl rollout restart deployment/vervium-cloudai

# Delete deployment
kubectl delete -f k8s/
```

## 📦 What's Deployed?

```
Kubernetes Cluster
├── 3 Pods (vervium-cloudai)
│   └── Each running Flask app on port 8080
├── 1 Service (NodePort 30080)
│   └── Load balances across pods
├── 1 ConfigMap (app configuration)
└── 1 Secret (SECRET_KEY)
```

**Features:**
- ✅ 3 replicas for high availability
- ✅ Health checks every 30 seconds
- ✅ Automatic restarts on failure
- ✅ Load balancing across pods
- ✅ Rolling updates (zero downtime)
- ✅ Resource limits (256Mi RAM, 500m CPU)

## 🔧 Troubleshooting

### Pods not starting?
```bash
# Check pod status
kubectl get pods -l app=vervium-cloudai
kubectl describe pod <pod-name>

# For Minikube: Load image
minikube image load vervium-cloudai:latest
kubectl rollout restart deployment/vervium-cloudai
```

### Can't access service?
```bash
# Docker Desktop: Use localhost
curl http://localhost:30080/api/health

# Minikube: Get URL
minikube service vervium-cloudai-service --url

# Or port-forward
kubectl port-forward service/vervium-cloudai-service 8080:8080
# Then: http://localhost:8080
```

### View logs
```bash
# Real-time logs from all pods
kubectl logs -l app=vervium-cloudai -f

# Specific pod
kubectl logs <pod-name>
```

## 🎯 Test All Endpoints

Set base URL:
```bash
# Docker Desktop
export BASE_URL="http://localhost:30080"

# Minikube
export BASE_URL=$(minikube service vervium-cloudai-service --url)
```

Test:
```bash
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

## 🧹 Cleanup

```bash
# Remove deployment
./cleanup-k8s.sh

# Or manually
kubectl delete -f k8s/

# Stop Minikube (if using Minikube)
minikube stop
```

## 📊 Scaling

```bash
# Scale to 5 replicas
kubectl scale deployment vervium-cloudai --replicas=5

# View scaling
kubectl get pods -l app=vervium-cloudai -w

# Scale back
kubectl scale deployment vervium-cloudai --replicas=3
```

## 🔄 Update Application

```bash
# Make code changes, then:
docker build -t vervium-cloudai:latest .

# For Minikube
minikube image load vervium-cloudai:latest

# Rolling update (zero downtime)
kubectl rollout restart deployment/vervium-cloudai

# Monitor rollout
kubectl rollout status deployment/vervium-cloudai
```

## 🌐 Architecture

```
┌─────────────────────────────────┐
│   Browser / curl / Postman      │
└────────────┬────────────────────┘
             │
             ▼
┌─────────────────────────────────┐
│  Service: vervium-cloudai-svc   │
│  NodePort: 30080 → 8080         │
└────────────┬────────────────────┘
             │ Load Balances
             ▼
┌─────────────────────────────────┐
│  Deployment: vervium-cloudai    │
│  ┌─────┐  ┌─────┐  ┌─────┐     │
│  │Pod 1│  │Pod 2│  │Pod 3│     │
│  │:8080│  │:8080│  │:8080│     │
│  └─────┘  └─────┘  └─────┘     │
└─────────────────────────────────┘
```

## 🎓 Learning Resources

- **Kubernetes Basics**: https://kubernetes.io/docs/tutorials/
- **kubectl Cheat Sheet**: https://kubernetes.io/docs/reference/kubectl/cheatsheet/
- **Docker Desktop K8s**: https://docs.docker.com/desktop/kubernetes/

## 📁 Project Structure

```
vervium-cloudai/
├── k8s/                      # Kubernetes manifests
│   ├── deployment.yaml       # App deployment (3 replicas)
│   ├── service.yaml          # NodePort service
│   ├── configmap.yaml        # Configuration
│   ├── secret.yaml           # Secrets
│   ├── ingress.yaml          # Ingress (optional)
│   └── hpa.yaml              # Auto-scaling (optional)
├── deploy-k8s.sh             # Automated deployment
├── cleanup-k8s.sh            # Cleanup script
├── k8s-commands.sh           # Useful commands
├── KUBERNETES_SETUP.md       # Setup guide
├── KUBERNETES_QUICK_START.md # Quick start
└── KUBERNETES_DEPLOYMENT.md  # Full documentation
```

## 🚦 Deployment Status

✅ **Docker Configuration** - Port 8080
✅ **Kubernetes Manifests** - All files ready
✅ **Deployment Scripts** - Automated & manual
✅ **Documentation** - Complete guides
✅ **GitHub** - All files committed

**Status:** Ready to deploy! 🎉

## 🔗 Links

- **GitHub**: https://github.com/prakashkonangi543/vervium-cloudai
- **Docker Hub**: (configure if needed)
- **AWS EC2**: http://32.236.225.110:5000 (also deployed)

## 🆘 Need Help?

1. **Setup issues?** → [KUBERNETES_SETUP.md](KUBERNETES_SETUP.md)
2. **Deployment issues?** → [KUBERNETES_QUICK_START.md](KUBERNETES_QUICK_START.md)
3. **Advanced topics?** → [KUBERNETES_DEPLOYMENT.md](KUBERNETES_DEPLOYMENT.md)

Or check logs:
```bash
kubectl logs -l app=vervium-cloudai --tail=100
kubectl describe deployment vervium-cloudai
```

---

**Ready to deploy?** Run `./deploy-k8s.sh` and you're live in 2 minutes! 🚀
