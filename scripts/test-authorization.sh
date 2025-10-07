#!/bin/bash

set -e

echo "🧪 Testing Istio Authorization Policies..."

# Get frontend pod name
FRONTEND_POD=$(kubectl get pod -n frontend -l app=frontend -o jsonpath='{.items[0].metadata.name}')

if [ -z "$FRONTEND_POD" ]; then
    echo "❌ Frontend pod not found"
    exit 1
fi

echo "🔍 Using frontend pod: $FRONTEND_POD"

# Function to test connectivity
test_connectivity() {
    local description="$1"
    echo ""
    echo "🔗 Testing: $description"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

    if kubectl exec -n frontend "$FRONTEND_POD" -- curl -s -w "\nHTTP Status: %{http_code}\nResponse time: %{time_total}s\n" --max-time 10 http://backend.backend.svc.cluster.local/api/data; then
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

# Test 2: Blocked connectivity
test_connectivity "Blocked connectivity (deny-all policy active)"

read -p "Press Enter to apply allow-frontend policy..."

# Apply allow policy
echo "✅ Applying allow-frontend authorization policy..."
kubectl apply -f istio/allow-frontend-policy.yaml

echo "⏳ Waiting for policy to take effect..."
sleep 5

# Test 3: Allowed connectivity
test_connectivity "Allowed connectivity (allow-frontend policy active)"

echo ""
echo "🏁 Authorization test completed!"
echo ""
echo "📊 Summary:"
echo "1. ✅ Without policies: Traffic flows freely"
echo "2. 🚫 With deny-all: Traffic is blocked"
echo "3. ✅ With allow-frontend: Traffic is allowed again"
echo ""
echo "🧹 To clean up policies:"
echo "kubectl delete authorizationpolicy -n backend --all"