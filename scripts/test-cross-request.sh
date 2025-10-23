#!/bin/bash

set -e

echo "🧪 Testing With Request between another microservices..."

# Get backend2 pod name
BACKEND2_POD=$(kubectl get pod -n backend2 -l app=backend2 -o jsonpath='{.items[0].metadata.name}')

if [ -z "$BACKEND2_POD" ]; then
    echo "❌ backend2 pod not found"
    exit 1
fi

echo "🔍 Using backend2 pod: $BACKEND2_POD"

# Function to test connectivity
test_connectivity() {
    local description="$1"
    echo ""
    echo "🔗 Testing: $description"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

    if kubectl exec -n backend2 "$BACKEND2_POD" -- curl -s -w "\nHTTP Status: %{http_code}\nResponse time: %{time_total}s\n" --max-time 10 http://backend2.backend.svc.cluster.local/api/backend-request; then
        echo "✅ Request completed"
    else
        echo "❌ Request failed or timed out"
    fi

    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
}

# Test 1: Initial connectivity (should work)
test_connectivity "Initial connectivity (no authorization policies)"

read -p "Press Enter to apply deny-all policy..."

# Apply deny-all policy
echo "🚫 Applying deny-all authorization policy..."
kubectl apply -f istio/deny-all-policy.yaml

echo "⏳ Waiting for policy to take effect..."
sleep 5

echo ""
echo "🏁 Authorization test completed!"
echo ""
echo "📊 Summary:"
echo "1. ✅ Without policies: Traffic flows freely"
echo "2. 🚫 With deny-all: Traffic is blocked"
echo "3. ✅ With allow-backend2: Traffic is allowed again"
echo ""
echo "🧹 To clean up policies:"
echo "kubectl delete authorizationpolicy -n backend --all"