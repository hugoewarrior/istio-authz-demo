#!/bin/bash

set -e

echo "🧹 Cleaning up Istio Authorization Demo..."

# Remove authorization policies
echo "🚫 Removing authorization policies..."
kubectl delete authorizationpolicy -n backend --all --ignore-not-found=true

# Remove services and deployments
echo "🗑️  Removing services and deployments..."
kubectl delete -f services/ --ignore-not-found=true

# Remove namespaces (this will also remove everything in them)
echo "📁 Removing namespaces..."
kubectl delete -f namespaces/ --ignore-not-found=true

echo "✅ Cleanup completed!"
echo ""
echo "📊 Verification:"
kubectl get namespaces | grep -E "(frontend|backend)" || echo "✅ No demo namespaces found"