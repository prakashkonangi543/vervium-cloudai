# Kubernetes Manifests for Vervium CloudAI

This directory contains all Kubernetes manifests needed to deploy Vervium CloudAI.

## Files

- **deployment.yaml** - Main application deployment (3 replicas)
- **service.yaml** - NodePort service on port 30080
- **configmap.yaml** - Application configuration
- **secret.yaml** - Sensitive data (SECRET_KEY)
- **ingress.yaml** - Ingress rules (optional)
- **hpa.yaml** - Horizontal Pod Autoscaler (optional)

## Quick Deploy

```bash
# From project root
kubectl apply -f k8s/

# Wait for ready
kubectl wait --for=condition=available --timeout=300s deployment/vervium-cloudai

# Check status
kubectl get all -l app=vervium-cloudai
```

## Access

**Docker Desktop:**
```bash
http://localhost:30080/api/health
```

**Minikube:**
```bash
minikube service vervium-cloudai-service --url
```

## Cleanup

```bash
kubectl delete -f k8s/
```

See [KUBERNETES_QUICK_START.md](../KUBERNETES_QUICK_START.md) for full instructions.
