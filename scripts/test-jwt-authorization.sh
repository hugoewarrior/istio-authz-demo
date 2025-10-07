#!/bin/bash

set -e

echo "🔐 Testing Istio JWT Authorization Policies..."

# Get frontend pod name
FRONTEND_POD=$(kubectl get pod -n frontend -l app=frontend -o jsonpath='{.items[0].metadata.name}')

if [ -z "$FRONTEND_POD" ]; then
    echo "❌ Frontend pod not found"
    exit 1
fi

echo "🔍 Using frontend pod: $FRONTEND_POD"

# Load JWT tokens
VALID_JWT="eyJhbGciOiJSUzI1NiIsImtpZCI6ImRoRmJxeG52cXdNIiwidHlwIjoiSldUIn0.eyJleHAiOjQ2ODU5ODk3MDAsImZvbyI6ImJhciIsImlhdCI6MTUzMjM4OTcwMCwiaXNzIjoiaXN0aW8tZGVtby1pc3N1ZXIiLCJzdWIiOiJmcm9udGVuZC1zZXJ2aWNlIiwiYXVkIjoiYmFja2VuZC1zZXJ2aWNlIn0.lHbf-wCRNMRQmPDdh_1J4vQz3k1nOqV-9qF4NU_f8gYeYdqQ9xGjNUlAy8FqRxCNtxuP1CrMxdBpxQ3yRzIhOQ"
INVALID_JWT="eyJhbGciOiJSUzI1NiIsImtpZCI6ImRoRmJxeG52cXdNIiwidHlwIjoiSldUIn0.eyJleHAiOjQ2ODU5ODk3MDAsImZvbyI6ImJhciIsImlhdCI6MTUzMjM4OTcwMCwiaXNzIjoid3JvbmctaXNzdWVyIiwic3ViIjoiZnJvbnRlbmQtc2VydmljZSIsImF1ZCI6ImJhY2tlbmQtc2VydmljZSJ9.invalidSignature"

# Function to test connectivity with JWT
test_jwt_request() {
    local description="$1"
    local jwt_token="$2"
    local expected_result="$3"

    echo ""
    echo "🔗 Testing: $description"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

    if [ -n "$jwt_token" ]; then
        echo "🎫 Using JWT: ${jwt_token:0:50}..."
        result=$(kubectl exec -n frontend "$FRONTEND_POD" -- curl -s -w "HTTP_STATUS:%{http_code}" -H "Authorization: Bearer $jwt_token" --max-time 10 http://backend.backend.svc.cluster.local/api/data)
    else
        echo "🚫 No JWT token"
        result=$(kubectl exec -n frontend "$FRONTEND_POD" -- curl -s -w "HTTP_STATUS:%{http_code}" --max-time 10 http://backend.backend.svc.cluster.local/api/data)
    fi

    # Extract HTTP status
    http_status=$(echo "$result" | grep -o "HTTP_STATUS:[0-9]*" | cut -d: -f2)
    response_body=$(echo "$result" | sed 's/HTTP_STATUS:[0-9]*$//')

    echo "📊 HTTP Status: $http_status"
    echo "📄 Response: $response_body"

    if [[ "$http_status" == "200" && "$expected_result" == "success" ]]; then
        echo "✅ Test PASSED - Request succeeded as expected"
    elif [[ "$http_status" != "200" && "$expected_result" == "fail" ]]; then
        echo "✅ Test PASSED - Request failed as expected"
    elif [[ "$http_status" == "200" && "$expected_result" == "fail" ]]; then
        echo "❌ Test FAILED - Request succeeded but should have failed"
    else
        echo "❌ Test FAILED - Request failed but should have succeeded"
    fi

    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
}

# Step 1: Test without any policies (should work)
echo "🚀 STEP 1: Testing without JWT policies (baseline)"
test_jwt_request "No JWT, No policies" "" "success"

read -p "Press Enter to apply JWT authentication policy..."

# Step 2: Apply JWT authentication policy
echo "🔐 Applying JWT authentication policy..."
kubectl apply -f istio/jwt-authentication-policy.yaml

echo "⏳ Waiting for JWT policy to take effect..."
sleep 10

# Step 3: Test with JWT authentication policy but no authorization policy
echo ""
echo "🚀 STEP 2: Testing with JWT authentication (validates JWT but allows all)"
test_jwt_request "No JWT, JWT auth enabled" "" "success"
test_jwt_request "Valid JWT, JWT auth enabled" "$VALID_JWT" "success"
test_jwt_request "Invalid JWT, JWT auth enabled" "$INVALID_JWT" "fail"

read -p "Press Enter to apply JWT authorization policy..."

# Step 4: Apply JWT authorization policy
echo "🛡️ Applying JWT authorization policy..."
kubectl apply -f istio/allow-frontend-policy.yaml

echo "⏳ Waiting for authorization policy to take effect..."
sleep 10

# Step 5: Test with both JWT authentication and authorization
echo ""
echo "🚀 STEP 3: Testing with JWT authentication + authorization"
test_jwt_request "No JWT, full JWT protection" "" "fail"
test_jwt_request "Valid JWT, full JWT protection" "$VALID_JWT" "success"
test_jwt_request "Invalid JWT, full JWT protection" "$INVALID_JWT" "fail"

echo ""
echo "🏁 JWT Authorization test completed!"
echo ""
echo "📊 Summary:"
echo "1. 🔓 No policies: All requests work"
echo "2. 🔐 JWT authentication only: Validates JWT but allows requests without JWT"
echo "3. 🛡️ JWT authentication + authorization: Requires valid JWT with correct claims"
echo ""
echo "🧹 To clean up policies:"
echo "kubectl delete requestauthentication -n backend jwt-backend"
echo "kubectl delete authorizationpolicy -n backend allow-frontend-jwt"