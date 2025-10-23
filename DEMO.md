# Pasos a Seguir

1. Instalamos Istio
`./istio-1.27.1/bin/istioctl install --set values.pilot.resources.requests.cpu=10m --set values.pilot.resources.requests.memory=64Mi -y`

2. Reiniciar los deployments 
`kubectl rollout restart deployment -n backend`
`kubectl rollout restart deployment -n frontend`


# Escenarios 
## Escenario 1: Zero Trust
Aplicamos la politica global para denegar en acceso en todo

`kubectl apply -f istio/deny-all-policy.yaml`

Simulamos un llamado desde `frontend` -> `backend` y `frontend` -> `backend2`

Request a backend: - DENIED
`kubectl exec -n frontend $(kubectl get pod -n frontend -l app=frontend -o jsonpath='{.items[0].metadata.name}') -- curl -s http://backend.backend.svc.cluster.local/api/data`

Request a backend2: - DENIED
`kubectl exec -n frontend $(kubectl get pod -n frontend -l app=frontend -o jsonpath='{.items[0].metadata.name}') -- curl -s http://backend2.backend.svc.cluster.local/api/data`


## Escenario 2: Aplica Política a backend
Aplicamos la politica solo a el ms de backend para que pueda ser consumido desde frontend en la ruta /api/data

`kubectl apply -f istio/allow-frontend-to-backend-policy.yaml`

Request a backend: - SUCCESS
`kubectl exec -n frontend $(kubectl get pod -n frontend -l app=frontend -o jsonpath='{.items[0].metadata.name}') -- curl -s http://backend.backend.svc.cluster.local/api/data`

Request a Backend2: - DENIED
`kubectl exec -n frontend $(kubectl get pod -n frontend -l app=frontend -o jsonpath='{.items[0].metadata.name}') -- curl -s http://backend2.backend.svc.cluster.local/api/data`


## Escenario 3: Aplicamos la politica a backend2
Fronent podrá consultar una ruta en específico `/api/backend-request`, pero la `/api/data` seguirá prohibida

`kubectl apply -f istio/allow-frontend-to-backend2-policy.yaml`

Debido a que backend2 se comunica por detrás con backend, se debe agregar una politica para permitir esta conexión
`kubectl apply -f istio/allow-backend2-to-backend-policy.yaml`

Request a Backend2: - DENIED
`kubectl exec -n frontend $(kubectl get pod -n frontend -l app=frontend -o jsonpath='{.items[0].metadata.name}') -- curl -s http://backend2.backend.svc.cluster.local/api/data`

Request a Backend2: - SUCCESS
`kubectl exec -n frontend $(kubectl get pod -n frontend -l app=frontend -o jsonpath='{.items[0].metadata.name}') -- curl -s http://backend2.backend.svc.cluster.local/api/backend-request`


## Escenario 4: Backend solo podrá recibir peticiones Authenticadas con JWT de Keycloak

`kubectl apply -f istio/backend-jwt-authentication-policy.yaml`

Llamamos nuevamente a backend2 en la ruta que llama a backend, pero nos fallará, debido a que requiere que la petición sea con un token de Keycloak

1. Request a backend2: - DENIED
`kubectl exec -n frontend $(kubectl get pod -n frontend -l app=frontend -o jsonpath='{.items[0].metadata.name}') -- curl -s http://backend2.backend.svc.cluster.local/api/backend-request"`

2. Generamos un token desde postman, simulando que lo haría backend2 antes de consultar a backend
3. Pegamos el token en el deployment
4. Redesplegamos el deployment y reiniciamos el pod
 `kubectl apply -f services/`

2. Reiniciar los deployments 
`kubectl rollout restart deployment -n backend`
`kubectl rollout restart deployment -n frontend`
