# Anexo 2 — Documentación de APIs e Integración

**Proyecto:** EduBío 360  
**Versión:** 3.3, copia de trabajo EFT  
**Fecha:** 14/12/2026  
**Asignatura:** DSY1104 — Desarrollo Full Stack II

## 1. Descripción general

React consume APIs REST que entregan y reciben JSON a través de Spring Cloud Gateway. El Gateway enruta a seis servicios: Auth, Academic, Guidance, Notification, Analytics e Import. Eureka registra y descubre servicios. MySQL conserva los datos y RabbitMQ desacopla eventos de orientación y notificación.

La copia de trabajo se valida localmente. Las URL AWS incluidas en documentos anteriores eran temporales y no deben presentarse como endpoint vigente de esta copia.

## 2. Direcciones locales

| Elemento | URL |
|---|---|
| Frontend | http://localhost:8088 |
| Gateway/API | http://localhost:8080 |
| Swagger UI | http://localhost:8080/swagger-ui/index.html |
| Contratos OpenAPI | /openapi/auth, /openapi/academic, /openapi/guidance, /openapi/notification, /openapi/analytics, /openapi/import |

## 3. Arquitectura de integración

~~~mermaid
flowchart LR
  U[Usuario en navegador] --> F[Frontend React]
  F -->|HTTP REST / JSON / Bearer JWT| G[Spring Cloud Gateway]
  G --> J[JwtGlobalFilter]
  J --> E[Eureka Discovery]
  E --> A[Auth Service]
  E --> AC[Academic Service]
  E --> GU[Guidance Service]
  E --> N[Notification Service]
  E --> AN[Analytics Service]
  E --> I[Import Service]
  A --> DB[(MySQL)]
  AC --> DB
  GU --> DB
  N --> DB
  AN --> DB
  I --> DB
  GU --> R[RabbitMQ]
  R --> N
~~~

## 4. Autenticación y autorización

1. Registro y login se encuentran expuestos como rutas públicas.
2. Login valida credenciales y devuelve un JWT.
3. El frontend envía el token mediante Authorization: Bearer.
4. JwtGlobalFilter verifica la firma y obtiene email y rol.
5. El Gateway incorpora X-User-Email y X-User-Role para los servicios internos.
6. El servicio aplica validaciones de negocio, propiedad y estado.
7. El frontend restringe rutas y acciones según el perfil; la autorización definitiva permanece en backend.

Respuestas principales:
- 200: operación de lectura o actualización completada.
- 201: registro creado.
- 204: eliminación o actualización sin cuerpo.
- 400: datos de entrada inválidos.
- 401: token ausente, inválido o vencido.
- 403: rol o permiso insuficiente.
- 404: recurso inexistente.
- 409: conflicto de negocio, por ejemplo correo duplicado o transición de estado no permitida.

## 5. Operaciones CRUD representativas

| Método | Endpoint | Entrada | Respuesta | Acceso |
|---|---|---|---|---|
| GET | /api/ofertas | q opcional | 200 y lista | Público |
| POST | /api/ofertas | OfertaRequest | 201 | ADMIN |
| PUT | /api/ofertas/{id} | OfertaRequest | 200 | ADMIN |
| DELETE | /api/ofertas/{id} | id | 204 | ADMIN |
| POST | /api/auth/login | LoginRequest | 200 y JWT | Público |
| GET | /api/auth/me | JWT | 200 y perfil | Autenticado |
| POST | /api/solicitudes | CrearSolicitudRequest | 201 | STUDENT |
| GET | /api/solicitudes/mias | JWT | 200 y solicitudes propias | STUDENT |
| PUT | /api/solicitudes/{id}/confirmar | id | 200 | ORIENTADOR |
| GET | /api/notificaciones/mias | JWT | 200 y avisos propios | Autenticado |

El inventario completo de 46 operaciones se encuentra en ANEXO3_INVENTARIO_APIS.md.

## 6. Ejemplo de flujo Full Stack

### 6.1 Crear una solicitud

Solicitud:
~~~http
POST /api/solicitudes
Content-Type: application/json
Authorization: Bearer [JWT]
~~~

Cuerpo:
~~~json
{
  "ofertaId": 1,
  "motivo": "Solicito orientación sobre esta alternativa académica.",
  "fechaHora": "2026-12-20T10:00:00",
  "ofertasComparadas": []
}
~~~

Respuesta esperada de creación:
~~~json
{
  "id": 1,
  "estado": "PENDIENTE",
  "ofertaId": 1,
  "motivo": "Solicito orientación sobre esta alternativa académica."
}
~~~

El identificador y otros campos exactos dependen de los datos existentes en la base local. La respuesta anterior es un ejemplo ilustrativo de la estructura y no una captura de una ejecución actual.

### 6.2 Consultar las solicitudes propias

El frontend solicita GET /api/solicitudes/mias con el JWT. El Gateway identifica al usuario y el servicio filtra por correo del estudiante autenticado. No se utiliza un identificador de usuario proporcionado libremente por el navegador para seleccionar las solicitudes de otra persona.

## 7. Modelo de datos

Bases lógicas creadas en MySQL:
- authdb
- academicdb
- guidancedb
- notificationdb
- analyticsdb
- importdb

~~~mermaid
erDiagram
  USERS ||--o{ USER_ROLES : tiene
  SEDES ||--o{ OFERTAS_ACADEMICAS : ofrece
  SOLICITUDES_ORIENTACION ||--o{ HISTORIAL_SOLICITUD : registra
  SOLICITUDES_ORIENTACION ||--o{ SOLICITUD_OFERTAS_COMPARADAS : compara
  NOTIFICACIONES ||--o{ ENVIOS_NOTIFICACION : registra
  METRICAS ||--o{ PUNTOS_METRICA : contiene
  IMPORTACIONES ||--o{ ERRORES_IMPORTACION : registra
~~~

| Base | Tabla | Campos y relación principal |
|---|---|---|
| authdb | users | id, email único, passwordHash, active y datos de perfil |
| authdb | user_roles | id, role_name, user_id; N:1 con users |
| academicdb | sedes | id, nombre, institución y comuna |
| academicdb | ofertas_academicas | id, carrera, modalidad, jornada, arancel, matrícula, sede_id; N:1 con sedes |
| guidancedb | solicitudes_orientacion | id, estudianteEmail, ofertaId, motivo, fechaHora, estado, orientadorEmail y fechas |
| guidancedb | historial_solicitud | id, estado, detalle, fecha, solicitud_id; N:1 con solicitudes |
| guidancedb | solicitud_ofertas_comparadas | solicitud_id y oferta_id |
| notificationdb | notificaciones | id, tipo, destinatario, mensaje, estado y createdAt |
| notificationdb | envios_notificacion | id, canal, estado, fecha, notificacion_id; N:1 con notificaciones |
| analyticsdb | metricas | id, nombre y descripción |
| analyticsdb | puntos_metrica | id, etiqueta, valor, metrica_id; N:1 con metricas |
| importdb | importaciones | id, archivo, estado y createdAt |
| importdb | errores_importacion | id, fila, mensaje, importacion_id; N:1 con importaciones |

Las referencias ofertaId, estudianteEmail y orientadorEmail entre servicios son campos escalares. No representan claves foráneas entre bases de datos separadas.

## 8. Evidencias y límites

Los scripts de validación incluidos en backend comprueban login por rol, CRUD de ofertas, respuestas 401/403/201/200/204/404, persistencia y proxy del frontend. Los resultados definitivos deben obtenerse ejecutando la rama eft-dsy1104-final. Esta documentación no afirma que una URL cloud temporal siga activa ni que una ejecución histórica equivalga a una prueba actual.
