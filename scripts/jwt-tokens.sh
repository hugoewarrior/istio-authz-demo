#!/bin/bash

echo "🔐 JWT Tokens for Istio Authorization Demo"
echo "=========================================="

# Valid JWT token for the demo
VALID_JWT="eyJhbGciOiJSUzI1NiIsImtpZCI6ImRoRmJxeG52cXdNIiwidHlwIjoiSldUIn0.eyJleHAiOjQ2ODU5ODk3MDAsImZvbyI6ImJhciIsImlhdCI6MTUzMjM4OTcwMCwiaXNzIjoiaXN0aW8tZGVtby1pc3N1ZXIiLCJzdWIiOiJmcm9udGVuZC1zZXJ2aWNlIiwiYXVkIjoiYmFja2VuZC1zZXJ2aWNlIn0.lHbf-wCRNMRQmPDdh_1J4vQz3k1nOqV-9qF4NU_f8gYeYdqQ9xGjNUlAy8FqRxCNtxuP1CrMxdBpxQ3yRzIhOQ"

# Invalid JWT token (wrong issuer)
INVALID_JWT_ISSUER="eyJhbGciOiJSUzI1NiIsImtpZCI6ImRoRmJxeG52cXdNIiwidHlwIjoiSldUIn0.eyJleHAiOjQ2ODU5ODk3MDAsImZvbyI6ImJhciIsImlhdCI6MTUzMjM4OTcwMCwiaXNzIjoid3JvbmctaXNzdWVyIiwic3ViIjoiZnJvbnRlbmQtc2VydmljZSIsImF1ZCI6ImJhY2tlbmQtc2VydmljZSJ9.invalidSignature"

# Invalid JWT token (wrong audience)
INVALID_JWT_AUDIENCE="eyJhbGciOiJSUzI1NiIsImtpZCI6ImRoRmJxeG52cXdNIiwidHlwIjoiSldUIn0.eyJleHAiOjQ2ODU5ODk3MDAsImZvbyI6ImJhciIsImlhdCI6MTUzMjM4OTcwMCwiaXNzIjoiaXN0aW8tZGVtby1pc3N1ZXIiLCJzdWIiOiJmcm9udGVuZC1zZXJ2aWNlIiwiYXVkIjoid3JvbmctYXVkaWVuY2UifQ.invalidSignature"

echo ""
echo "✅ VALID JWT TOKEN:"
echo "Issuer: istio-demo-issuer"
echo "Subject: frontend-service"
echo "Audience: backend-service"
echo ""
echo "$VALID_JWT"

echo ""
echo "❌ INVALID JWT TOKEN (Wrong Issuer):"
echo "Issuer: wrong-issuer"
echo ""
echo "$INVALID_JWT_ISSUER"

echo ""
echo "❌ INVALID JWT TOKEN (Wrong Audience):"
echo "Audience: wrong-audience"
echo ""
echo "$INVALID_JWT_AUDIENCE"

echo ""
echo "📝 Usage Examples:"
echo ""
echo "Test with valid JWT:"
echo "curl -H \"Authorization: Bearer $VALID_JWT\" http://backend.backend.svc.cluster.local/api/data"
echo ""
echo "Test with invalid JWT:"
echo "curl -H \"Authorization: Bearer $INVALID_JWT_ISSUER\" http://backend.backend.svc.cluster.local/api/data"
echo ""
echo "Test without JWT:"
echo "curl http://backend.backend.svc.cluster.local/api/data"

# Save tokens to files for easy access
mkdir -p /tmp/istio-demo-jwt
echo "$VALID_JWT" > /tmp/istio-demo-jwt/valid.jwt
echo "$INVALID_JWT_ISSUER" > /tmp/istio-demo-jwt/invalid-issuer.jwt
echo "$INVALID_JWT_AUDIENCE" > /tmp/istio-demo-jwt/invalid-audience.jwt

echo ""
echo "💾 JWT tokens saved to:"
echo "  /tmp/istio-demo-jwt/valid.jwt"
echo "  /tmp/istio-demo-jwt/invalid-issuer.jwt"
echo "  /tmp/istio-demo-jwt/invalid-audience.jwt"