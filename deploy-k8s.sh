#!/bin/bash
# Vervium CloudAI - Kubernetes Deployment Script
# This script deploys the application to a local Kubernetes cluster

set -e

echo "=================================="
echo "Vervium CloudAI - K8s Deployment"
echo "=================================="
echo ""

# Color codes for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

# Check if kubectl is installed
if ! command -v kubectl &> /dev/null; then
    print_error "kubectl is not installed. Please install kubectl first."
    exit 1
fi

# Check if cluster is accessible
if ! kubectl cluster-info &> /dev/null; then
    print_error "Cannot connect to Kubernetes cluster. Please ensure your cluster is running."
    exit 1
fi

print_status "Connected to Kubernetes cluster"
kubectl cluster-info

# Check if Docker image exists
print_status "Checking if Docker image exists..."
if ! docker images | grep -q "vervium-cloudai"; then
    print_warning "Docker image not found. Building image..."
    docker build -t vervium-cloudai:latest .
    print_status "Docker image built successfully"
else
    print_status "Docker image found"
fi

# For Minikube: Load image into Minikube
if kubectl config current-context | grep -q "minikube"; then
    print_status "Detected Minikube. Loading image into Minikube..."
    minikube image load vervium-cloudai:latest
    print_status "Image loaded into Minikube"
fi

# Create namespace (optional)
print_status "Creating namespace (if not exists)..."
kubectl create namespace vervium-cloudai --dry-run=client -o yaml | kubectl apply -f -

# Apply Kubernetes resources
print_status "Applying Kubernetes resources..."

# Apply in order: ConfigMap, Secret, Deployment, Service, Ingress, HPA
kubectl apply -f k8s/configmap.yaml
kubectl apply -f k8s/secret.yaml
kubectl apply -f k8s/deployment.yaml
kubectl apply -f k8s/service.yaml

# Optional: Apply Ingress (requires ingress controller)
read -p "Do you want to apply Ingress? (y/n) " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    kubectl apply -f k8s/ingress.yaml
    print_status "Ingress applied"
fi

# Optional: Apply HPA (requires metrics server)
read -p "Do you want to apply Horizontal Pod Autoscaler? (y/n) " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    kubectl apply -f k8s/hpa.yaml
    print_status "HPA applied"
fi

# Wait for deployment to be ready
print_status "Waiting for deployment to be ready..."
kubectl wait --for=condition=available --timeout=300s deployment/vervium-cloudai

# Get deployment status
print_status "Deployment Status:"
kubectl get deployments vervium-cloudai
kubectl get pods -l app=vervium-cloudai
kubectl get services vervium-cloudai-service

echo ""
print_status "Deployment completed successfully!"
echo ""

# Show access instructions
echo "=================================="
echo "Access Information"
echo "=================================="
echo ""

# Get NodePort
NODE_PORT=$(kubectl get service vervium-cloudai-service -o jsonpath='{.spec.ports[0].nodePort}')

if kubectl config current-context | grep -q "minikube"; then
    MINIKUBE_IP=$(minikube ip)
    echo "Service URL (Minikube): http://${MINIKUBE_IP}:${NODE_PORT}"
    echo "To access: minikube service vervium-cloudai-service"
elif kubectl config current-context | grep -q "docker-desktop"; then
    echo "Service URL (Docker Desktop): http://localhost:${NODE_PORT}"
else
    echo "Service NodePort: ${NODE_PORT}"
    echo "Get node IP with: kubectl get nodes -o wide"
fi

echo ""
echo "Health Check: curl http://<IP>:${NODE_PORT}/api/health"
echo ""
echo "To view logs: kubectl logs -l app=vervium-cloudai --tail=100 -f"
echo "To scale: kubectl scale deployment vervium-cloudai --replicas=5"
echo "To delete: kubectl delete -f k8s/"
echo ""
