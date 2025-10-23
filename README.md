# To install istio: 

./istio-1.27.1/bin/istioctl install --set values.pilot.resources.requests.cpu=10m --set values.pilot.resources.requests.memory=64Mi -y

## Restart the pods after installation
kubectl rollout restart deployment -n backend
kubectl rollout restart deployment -n frontend

# Istio JWT-Based Service Authorization Demo

This demo demonstrates Istio service mesh JWT-based authorization between two services in different namespaces, showing how to secure service-to-service communication using JSON Web Tokens.

## Architecture

- **Frontend Service** (namespace: `frontend`) - Makes HTTP calls to backend with/without JWT tokens
- **Backend Service** (namespace: `backend`) - Provides a simple API protected by JWT validation
- **Istio JWT Authentication** - Validates JWT tokens and extracts claims
- **Istio Authorization Policies** - Controls access based on JWT claims

## Prerequisites

- Kubernetes cluster
- Istio installed with sidecar injection enabled
- kubectl configured

## Quick Start

### Option 1: Basic Authorization Demo

1. Deploy the demo:
   ```bash
   ./scripts/deploy.sh
   ```

2. Test basic authorization:
   ```bash
   ./scripts/test-authorization.sh
   ```

### Option 2: JWT Authorization Demo

1. Deploy the demo:
   ```bash
   ./scripts/deploy.sh
   ```

2. Test JWT-based authorization:
   ```bash
   ./scripts/test-jwt-authorization.sh
   ```

3. View JWT tokens:
   ```bash
   ./scripts/jwt-tokens.sh
   ```

### Option 3: Interactive Web UI

1. Deploy and set up port forwarding:
   ```bash
   ./scripts/deploy.sh
   ./scripts/port-forward.sh
   ```

2. Open browser and navigate to:
   - Frontend UI: http://localhost:8080
   - Backend API: http://localhost:8081

3. Test different JWT scenarios using the web interface

## What This Demo Shows

### Basic Authorization
1. **No Policies**: Traffic flows freely between services
2. **Deny-All Policy**: All traffic is blocked
3. **Allow Policy**: Only frontend service can access backend

### JWT Authorization
1. **JWT Authentication**: Validates JWT token format and signature
2. **JWT Authorization**: Requires specific claims (issuer, subject, audience)
3. **Invalid JWT Handling**: Rejects requests with invalid or missing JWTs
4. **Claim-Based Access**: Only tokens with correct claims are allowed

## JWT Token Details

The demo uses JWT tokens with these claims:
- **Issuer (iss)**: `istio-demo-issuer`
- **Subject (sub)**: `frontend-service`
- **Audience (aud)**: `backend-service`

### Valid JWT Example
```
Header: {
  "alg": "RS256",
  "kid": "dhFbqxnvqwM",
  "typ": "JWT"
}

Payload: {
  "exp": 4685989700,
  "iat": 1532389700,
  "iss": "istio-demo-issuer",
  "sub": "frontend-service",
  "aud": "backend-service"
}
```

## Files Structure

- `namespaces/` - Kubernetes namespace definitions with Istio injection
- `services/` - Application deployments with JWT-aware configurations
- `istio/` - JWT authentication and authorization policies
  - `jwt-authentication-policy.yaml` - JWT validation configuration
  - `allow-frontend-policy.yaml` - JWT claim-based authorization
  - `deny-all-policy.yaml` - Deny all access policy
- `scripts/` - Automation and testing scripts
  - `deploy.sh` - Deploy all components
  - `test-jwt-authorization.sh` - Test JWT authorization flow
  - `jwt-tokens.sh` - Display JWT tokens and examples
  - `cleanup.sh` - Remove all demo components

## Testing Scenarios

### Manual Testing with kubectl

```bash
# Test without JWT (should fail with JWT policies)
kubectl exec -n frontend $(kubectl get pod -n frontend -l app=frontend -o jsonpath='{.items[0].metadata.name}') -- \
  curl -s http://backend.backend.svc.cluster.local/api/data

# Test with valid JWT (should succeed)
kubectl exec -n frontend $(kubectl get pod -n frontend -l app=frontend -o jsonpath='{.items[0].metadata.name}') -- \
  curl -s -H "Authorization: Bearer <VALID_JWT>" http://backend.backend.svc.cluster.local/api/data

# Test with invalid JWT (should fail)
kubectl exec -n frontend $(kubectl get pod -n frontend -l app=frontend -o jsonpath='{.items[0].metadata.name}') -- \
  curl -s -H "Authorization: Bearer invalid.jwt.token" http://backend.backend.svc.cluster.local/api/data
```

## Cleanup

```bash
./scripts/cleanup.sh
```

## Advanced Features

- **JWKS Integration**: Uses Istio's sample JWKS for JWT validation
- **Claim Extraction**: JWT claims are extracted and available in headers
- **Offline Mode**: Includes inline JWKS for environments without internet access
- **Web UI Testing**: Interactive interface for testing different JWT scenarios