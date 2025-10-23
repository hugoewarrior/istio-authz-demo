#!/bin/bash

set -e

echo "🚀 Deploying Istio Authorization Demo..."

# Check if kubectl is available
if ! command -v kubectl &> /dev/null; then
    echo "❌ kubectl is not installed or not in PATH"
    exit 1
fi

# Check if cluster is accessible
if ! kubectl cluster-info &> /dev/null; then
    echo "❌ Cannot connect to Kubernetes cluster"
    exit 1
fi

# Deploy namespaces
echo "📁 Creating namespaces..."
kubectl apply -f namespaces/

# Wait for namespaces to be ready
echo "⏳ Waiting for namespaces to be ready..."
until kubectl get namespace frontend -o jsonpath='{.status.phase}' 2>/dev/null | grep -q "Active"; do sleep 2; done
echo "✓ Frontend namespace is active"
until kubectl get namespace backend -o jsonpath='{.status.phase}' 2>/dev/null | grep -q "Active"; do sleep 2; done
echo "✓ Backend namespace is active"

# Deploy services
echo "🏗️  Deploying services..."
kubectl apply -f services/

# Wait for deployments to be ready
echo "⏳ Waiting for deployments to be ready..."
kubectl wait --for=condition=available deployment/frontend -n frontend --timeout=300s
kubectl wait --for=condition=available deployment/backend -n backend --timeout=300s
kubectl wait --for=condition=available deployment/backend2 -n backend --timeout=300s

# Check if pods are running
echo "🔍 Checking pod status..."
kubectl get pods -n frontend
kubectl get pods -n backend

echo "✅ Demo deployed successfully!"
echo ""
echo "📝 Next steps:"
echo "1. Test initial connectivity (should work without authorization policies):"
echo "   kubectl exec -n frontend \$(kubectl get pod -n frontend -l app=frontend -o jsonpath='{.items[0].metadata.name}') -- curl -s http://backend.backend.svc.cluster.local/api/data"
echo "   kubectl exec -n frontend \$(kubectl get pod -n frontend -l app=frontend -o jsonpath='{.items[0].metadata.name}') -- curl -s http://backend2.backend.svc.cluster.local/api/data"
echo ""
echo "2. Apply deny-all policy:"
echo "   kubectl apply -f istio/deny-all-policy.yaml"
echo ""
echo "3. Test blocked connectivity:"
echo "   kubectl exec -n frontend \$(kubectl get pod -n frontend -l app=frontend -o jsonpath='{.items[0].metadata.name}') -- curl -s http://backend.backend.svc.cluster.local/api/data"
echo "   kubectl exec -n frontend \$(kubectl get pod -n frontend -l app=frontend -o jsonpath='{.items[0].metadata.name}') -- curl -s http://backend2.backend.svc.cluster.local/api/data"
echo ""
echo "4. Apply allow policy:"
echo "   kubectl apply -f istio/allow-frontend-to-backend-policy.yaml"
echo ""
echo "5. Test allowed connectivity:"
echo "   kubectl exec -n frontend \$(kubectl get pod -n frontend -l app=frontend -o jsonpath='{.items[0].metadata.name}') -- curl -s http://backend.backend.svc.cluster.local/api/data"
echo "   kubectl exec -n frontend \$(kubectl get pod -n frontend -l app=frontend -o jsonpath='{.items[0].metadata.name}') -- curl -s http://backend2.backend.svc.cluster.local/api/data"
echo ""
echo "Or run: ./scripts/test-authorization.sh"