## Ingress controller
* Treafik externo: entreda de todo el trafico desde internet.
* Traefik interno: Api Gateway compartido para la comunicación entre namespaces dentro del perimetro.
* Eliminar el uso de api gateway por namespace.

## Politicas de seguridad
* NetworkPolicies por defecto, cada namespace no puede consumir directamente a otro.
* Todo el trafico interno debe pasar por ingress interno.
* lograr Zero Trust interno y externo.
* Utilizar forwardAuth en ambos ingress.

## Centralización y autorización basica en el ingress.
* Configurar en el ingress interno y externo middlewares para: 
    - Validación de JWT.
    - Rate limiting, logging, CORS.
Usar ForwardAuth con un servicio de Autenticación centralizado.
        - Esto garantiza que ningun request entre namespaces pasen sin estar autenticado/autorizado a nivel basico.

## Autorización de negocio
* Cada microservicio debe validar claims/roles para reglas de negocio especificas.
    - Aunque el Gateway filtre requests, cada microservicio valida lo suyo. Si alguien burla el Gateway, sigue estando protegido.
* Esto debe aplicar para REST, SOCKET, SOAP, GRPC y Eventos.
* Utilizar openFGA como motor de permisos.

## Gobernanza de namespaces y equipos.
* Cada equipo tiene su namespaces asignado y no debe poder desplegar en el de otro equipo.

## Opcional: gateway dedicados solo para casos especiales.
* Si un equipo requiere features avanzados que Treafik no da por (ej. Developer portal, transformaciones de API, etc.), puede desplegar un gateway propio (yarp, kong, apisix, etc) dentro del namespace. Esto debe ser revisado por el Lead de arquitectura.
* Este gateway de igual forma debe ir detras del ingress.

## Diagrama
https://lucid.app/lucidchart/5895bdd9-9a77-42c9-ba89-f1b4724bfa05/edit?invitationId=inv_fc8ab210-f86a-4945-b03c-f3ec0d3e268c&page=0ICoSu3uLP9J#