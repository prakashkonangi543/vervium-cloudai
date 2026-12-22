#!/bin/bash
# Vervium CloudAI - Kubernetes Quick Commands
# Collection of useful kubectl commands for managing the application

echo "=================================="
echo "Vervium CloudAI - K8s Commands"
echo "=================================="
echo ""

# Check cluster info
echo "1. CLUSTER INFO"
echo "kubectl cluster-info"
echo "kubectl get nodes"
echo ""

# View deployments
echo "2. VIEW DEPLOYMENTS"
echo "kubectl get deployments"
echo "kubectl describe deployment vervium-cloudai"
echo "kubectl get pods -l app=vervium-cloudai"
echo "kubectl get pods -l app=vervium-cloudai -w  # Watch mode"
echo ""

# View services
echo "3. VIEW SERVICES"
echo "kubectl get services"
echo "kubectl describe service vervium-cloudai-service"
echo ""

# View logs
echo "4. VIEW LOGS"
echo "kubectl logs -l app=vervium-cloudai --tail=50"
echo "kubectl logs -l app=vervium-cloudai -f  # Follow mode"
echo "kubectl logs <pod-name>"
echo ""

# Scaling
echo "5. SCALING"
echo "kubectl scale deployment vervium-cloudai --replicas=5"
echo "kubectl autoscale deployment vervium-cloudai --min=2 --max=10 --cpu-percent=80"
echo "kubectl get hpa"
echo ""

# Rolling updates
echo "6. ROLLING UPDATES"
echo "kubectl set image deployment/vervium-cloudai vervium-cloudai=vervium-cloudai:v2"
echo "kubectl rollout status deployment/vervium-cloudai"
echo "kubectl rollout history deployment/vervium-cloudai"
echo "kubectl rollout undo deployment/vervium-cloudai"
echo ""

# Execute commands in pod
echo "7. EXECUTE COMMANDS"
echo "kubectl exec -it <pod-name> -- /bin/bash"
echo "kubectl exec -it <pod-name> -- curl http://localhost:8080/api/health"
echo ""

# Port forwarding
echo "8. PORT FORWARDING"
echo "kubectl port-forward service/vervium-cloudai-service 8080:8080"
echo "kubectl port-forward deployment/vervium-cloudai 8080:8080"
echo ""

# View all resources
echo "9. VIEW ALL RESOURCES"
echo "kubectl get all -l app=vervium-cloudai"
echo "kubectl get configmap vervium-cloudai-config -o yaml"
echo "kubectl get secret vervium-cloudai-secret -o yaml"
echo ""

# Troubleshooting
echo "10. TROUBLESHOOTING"
echo "kubectl describe pod <pod-name>"
echo "kubectl logs <pod-name> --previous  # Previous container logs"
echo "kubectl get events --sort-by=.metadata.creationTimestamp"
echo ""

# Testing
echo "11. TESTING"
echo "# Get service URL first"
echo "NODE_PORT=\$(kubectl get service vervium-cloudai-service -o jsonpath='{.spec.ports[0].nodePort}')"
echo "# For Minikube:"
echo "MINIKUBE_IP=\$(minikube ip)"
echo "curl http://\${MINIKUBE_IP}:\${NODE_PORT}/api/health"
echo "# For Docker Desktop:"
echo "curl http://localhost:\${NODE_PORT}/api/health"
echo ""

# Cleanup
echo "12. CLEANUP"
echo "kubectl delete -f k8s/"
echo "kubectl delete deployment vervium-cloudai"
echo "kubectl delete service vervium-cloudai-service"
echo ""
