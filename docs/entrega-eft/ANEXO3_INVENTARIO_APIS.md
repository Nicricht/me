# Anexo 3 — Inventario de APIs EduBío 360

**Versión:** 3.3 · **Fecha:** 14/12/2026 · **Total:** 46 operaciones  
**Base local:** http://localhost:8080  
**Swagger UI:** http://localhost:8080/swagger-ui/index.html

El inventario se contrastó con los controladores y las reglas de acceso del Gateway de la copia de trabajo. Las respuestas indicadas son los códigos de éxito configurados; las pruebas de ejecución se informan por separado.

| # | Método | Endpoint | Descripción | Entrada principal | Respuesta de éxito | Acceso | Servicio |
|---:|---|---|---|---|---|---|---|
| 1 | GET | /api/ofertas | Lista ofertas académicas; permite búsqueda textual. | q opcional (query) | 200 OK | Pública, sin JWT | academic |
| 2 | POST | /api/ofertas | Crea una oferta académica. | OfertaRequest | 201 Created | ADMIN | academic |
| 3 | DELETE | /api/ofertas/{id} | Elimina una oferta. | id (path) | 204 No Content | ADMIN | academic |
| 4 | GET | /api/ofertas/{id} | Obtiene el detalle de una oferta. | id (path) | 200 OK | Pública, sin JWT | academic |
| 5 | PUT | /api/ofertas/{id} | Actualiza una oferta académica. | id (path) + OfertaRequest | 200 OK | ADMIN | academic |
| 6 | GET | /api/sedes | Lista las sedes disponibles. | Sin cuerpo | 200 OK | Pública, sin JWT | academic |
| 7 | GET | /api/analytics/resumen | Entrega el resumen de métricas. | Sin cuerpo | 200 OK | Cualquier rol autenticado | analytics |
| 8 | GET | /api/metricas | Lista las métricas registradas. | Sin cuerpo | 200 OK | Cualquier rol autenticado | analytics |
| 9 | POST | /api/metricas | Crea una métrica y sus puntos. | MetricaRequest | 201 Created | ADMIN | analytics |
| 10 | DELETE | /api/metricas/{id} | Elimina una métrica. | id (path) | 204 No Content | ADMIN | analytics |
| 11 | GET | /api/metricas/{id} | Obtiene una métrica por identificador. | id (path) | 200 OK | Cualquier rol autenticado | analytics |
| 12 | PUT | /api/metricas/{id} | Actualiza una métrica y sus puntos. | id (path) + MetricaRequest | 200 OK | ADMIN | analytics |
| 13 | POST | /api/auth/login | Autentica credenciales y entrega JWT. | LoginRequest: email, password | 200 OK | Pública, sin JWT | auth |
| 14 | GET | /api/auth/me | Consulta el perfil de la sesión actual. | X-User-Email (header, inyectado por Gateway) | 200 OK | Cualquier rol autenticado | auth |
| 15 | PUT | /api/auth/me | Actualiza los datos del perfil propio. | X-User-Email + ProfileData | 200 OK | Cualquier rol autenticado | auth |
| 16 | POST | /api/auth/refresh | Renueva el token vigente. | Authorization: Bearer JWT | 200 OK | Cualquier rol autenticado | auth |
| 17 | POST | /api/auth/register | Registra una cuenta de estudiante. | RegisterRequest: email, password y perfil opcional | 201 Created | Pública, sin JWT | auth |
| 18 | GET | /api/usuarios | Lista usuarios. | Sin cuerpo | 200 OK | ADMIN | auth |
| 19 | POST | /api/usuarios | Crea una cuenta y asigna rol. | UserRequest | 201 Created | ADMIN | auth |
| 20 | DELETE | /api/usuarios/{id} | Elimina una cuenta. | id (path) | 204 No Content | ADMIN | auth |
| 21 | GET | /api/usuarios/{id} | Consulta una cuenta. | id (path) | 200 OK | ADMIN | auth |
| 22 | PUT | /api/usuarios/{id} | Actualiza cuenta, rol, estado y perfil. | id (path) + UserRequest | 200 OK | ADMIN | auth |
| 23 | GET | /api/solicitudes | Lista todas las solicitudes para administración. | Sin cuerpo | 200 OK | ADMIN | guidance |
| 24 | POST | /api/solicitudes | Crea una solicitud de orientación propia. | CrearSolicitudRequest: ofertaId, motivo, fechaHora, ofertasComparadas opcional | 201 Created | STUDENT | guidance |
| 25 | GET | /api/solicitudes/disponibles | Consulta solicitudes disponibles o asignadas al orientador. | X-User-Email + X-User-Role | 200 OK | ORIENTADOR | guidance |
| 26 | GET | /api/solicitudes/mias | Lista las solicitudes del estudiante autenticado. | X-User-Email + X-User-Role | 200 OK | STUDENT | guidance |
| 27 | DELETE | /api/solicitudes/{id} | Elimina una solicitud propia según reglas del servicio. | id + cabeceras de identidad | 204 No Content | STUDENT, propietario | guidance |
| 28 | GET | /api/solicitudes/{id} | Consulta una solicitud individual. | id (path) | 200 OK | ADMIN en modo estricto del Gateway | guidance |
| 29 | PUT | /api/solicitudes/{id} | Actualiza motivo y fecha de una solicitud propia. | id + ActualizarSolicitudRequest | 200 OK | STUDENT, propietario | guidance |
| 30 | PUT | /api/solicitudes/{id}/cancelar | Cancela una solicitud propia si el estado lo permite. | id + cabeceras de identidad | 200 OK | STUDENT, propietario | guidance |
| 31 | PUT | /api/solicitudes/{id}/confirmar | Confirma y asigna la solicitud al orientador. | id + cabeceras de identidad | 200 OK | ORIENTADOR | guidance |
| 32 | PUT | /api/solicitudes/{id}/gestionar | Registra estado, resultado, fecha y observación. | id + GestionSolicitudRequest | 200 OK | ORIENTADOR asignado | guidance |
| 33 | PUT | /api/solicitudes/{id}/reprogramar | Solicita una nueva fecha para una solicitud propia. | id + ActualizarSolicitudRequest | 200 OK | STUDENT, propietario | guidance |
| 34 | GET | /api/importaciones | Lista importaciones. | Sin cuerpo | 200 OK | ADMIN | import |
| 35 | POST | /api/importaciones | Registra una importación y sus errores. | ImportacionRequest | 201 Created | ADMIN | import |
| 36 | POST | /api/importaciones/archivo | Valida un archivo cargado. | multipart/form-data: file; X-User-Role | 201 Created | ADMIN | import |
| 37 | DELETE | /api/importaciones/{id} | Elimina una importación. | id (path) | 204 No Content | ADMIN | import |
| 38 | GET | /api/importaciones/{id} | Consulta una importación. | id (path) | 200 OK | ADMIN | import |
| 39 | PUT | /api/importaciones/{id} | Actualiza una importación. | id (path) + ImportacionRequest | 200 OK | ADMIN | import |
| 40 | GET | /api/notificaciones | Lista notificaciones para administración. | Sin cuerpo | 200 OK | ADMIN | notification |
| 41 | POST | /api/notificaciones | Crea una notificación. | NotificacionRequest: tipo, destinatario, mensaje | 201 Created | ADMIN | notification |
| 42 | GET | /api/notificaciones/mias | Lista notificaciones del usuario autenticado. | X-User-Email | 200 OK | Cualquier rol autenticado, solo propias | notification |
| 43 | PUT | /api/notificaciones/mias/leidas | Marca como leídas las notificaciones propias. | X-User-Email | 204 No Content | Cualquier rol autenticado, solo propias | notification |
| 44 | DELETE | /api/notificaciones/{id} | Elimina una notificación. | id (path) | 204 No Content | ADMIN | notification |
| 45 | GET | /api/notificaciones/{id} | Obtiene una notificación. | id (path) | 200 OK | ADMIN | notification |
| 46 | PUT | /api/notificaciones/{id} | Actualiza una notificación. | id (path) + NotificacionRequest | 200 OK | ADMIN | notification |

## Notas de seguridad y uso

- Las rutas de login y registro son públicas.
- El resto de operaciones requiere JWT válido, salvo las rutas públicas de consulta de ofertas y sedes cuando está activo el modo estricto.
- ADMIN gestiona usuarios, ofertas, importaciones, notificaciones administrativas y modificaciones de métricas.
- STUDENT crea y gestiona únicamente sus solicitudes.
- ORIENTADOR consulta solicitudes disponibles y gestiona las que tiene asignadas.
- Las rutas de solicitudes validan además propietario, responsable y estado en el servicio.
- El Gateway devuelve 401 para token ausente o inválido y 403 para acceso no autorizado.
- Las URL cloud de la versión anterior eran temporales; este inventario utiliza las direcciones locales de la copia EFT.
