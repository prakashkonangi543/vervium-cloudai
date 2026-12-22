#!/bin/bash
# Vervium CloudAI - Kubernetes Cleanup Script
# This script removes all Kubernetes resources for the application

set -e

echo "=================================="
echo "Vervium CloudAI - K8s Cleanup"
echo "=================================="
echo ""

# Color codes
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

print_status() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

# Confirm deletion
read -p "Are you sure you want to delete all Vervium CloudAI resources? (y/n) " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "Cleanup cancelled"
    exit 0
fi

# Delete resources
print_status "Deleting Kubernetes resources..."

# Delete in reverse order
kubectl delete -f k8s/hpa.yaml --ignore-not-found=true
kubectl delete -f k8s/ingress.yaml --ignore-not-found=true
kubectl delete -f k8s/service.yaml --ignore-not-found=true
kubectl delete -f k8s/deployment.yaml --ignore-not-found=true
kubectl delete -f k8s/secret.yaml --ignore-not-found=true
kubectl delete -f k8s/configmap.yaml --ignore-not-found=true

# Optional: Delete namespace
read -p "Do you want to delete the vervium-cloudai namespace? (y/n) " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    kubectl delete namespace vervium-cloudai --ignore-not-found=true
    print_status "Namespace deleted"
fi

print_status "Cleanup completed!"
echo ""

# Verify deletion
print_status "Verifying deletion..."
if kubectl get deployment vervium-cloudai 2>/dev/null; then
    print_warning "Some resources still exist"
else
    print_status "All resources deleted successfully"
fi
