# EduBío 360 — Especificación de Requisitos del Software (ERS)

**Asignatura:** DSY1104 — Desarrollo Full Stack II  
**Versión:** 3.3 (copia de trabajo EFT)  
**Fecha:** 14/12/2026  
**Estado:** documento de trabajo; requiere revisión, aprobación y firmas del equipo.  
**Repositorio de trabajo:** Nicricht/me, rama eft-dsy1104-final.

## Control de cambios

| Versión | Fecha | Descripción |
|---|---|---|
| 3.2 | 24/11/2026 | ERS EP3 inicial: catálogo, orientación, APIs, autenticación y roles. |
| 3.3 | 14/12/2026 | Sincronización documental para la copia de trabajo EFT; se precisan instalación local, modelo de datos y trazabilidad. |

## 1. Introducción

### 1.1 Propósito

Definir el alcance, actores y requisitos verificables de EduBío 360 para orientar el desarrollo, las pruebas y la validación del sistema en la Evaluación Final Transversal de DSY1104.

### 1.2 Ámbito del sistema

EduBío 360 es una aplicación web orientada a explorar y comparar alternativas de educación superior de la Región del Biobío, consultar sedes y gestionar solicitudes de orientación académica. El sistema no realiza procesos oficiales de admisión ni representa institucionalmente a las entidades educativas.

### 1.3 Definiciones

- **ERS:** Especificación de Requisitos del Software.
- **REST:** estilo de comunicación mediante recursos HTTP.
- **JWT:** token firmado utilizado para identificar una sesión.
- **RBAC:** control de acceso basado en roles.
- **CRUD:** crear, consultar, actualizar y eliminar registros.
- **Gateway:** punto de entrada que enruta solicitudes a los servicios backend.

### 1.4 Referencias

- Pauta EFT DSY1104 adjunta por el equipo.
- Documento Maestro EduBío 360 V2.
- ERS EP3 revisión 3.2.
- Anexo 2 de APIs e Integración.
- Anexo 3 de Documentación de APIs.
- Anexo 4 de Manual de usuario.
- Código fuente de la rama eft-dsy1104-final de Nicricht/me.

### 1.5 Organización

La sección 2 describe el producto y sus usuarios. La sección 3 especifica interfaces, requisitos funcionales y no funcionales. La sección 4 resume el modelo de datos y la sección 5 establece criterios de aceptación y trazabilidad.

## 2. Descripción general

### 2.1 Perspectiva del producto

La solución se compone de un frontend React y un backend Java/Spring Boot dividido en servicios. El frontend consume APIs REST JSON a través de Spring Cloud Gateway. Eureka realiza el descubrimiento de servicios y MySQL conserva la información. RabbitMQ desacopla el evento de confirmación de orientación y el procesamiento de notificaciones.

Componentes identificados en el código:
- Frontend: React 19, TypeScript, Vite, React Router y Bootstrap 5.
- Backend: Java 21, Spring Boot, Spring Data JPA y Spring Cloud Gateway.
- Servicios: Auth, Academic, Guidance, Notification, Analytics e Import.
- Persistencia: seis bases lógicas MySQL.
- Comunicación: HTTP/HTTPS, JSON, JWT Bearer y mensajería RabbitMQ.

### 2.2 Funciones principales

1. Consultar catálogo, detalles de carreras y sedes.
2. Buscar, filtrar y comparar ofertas académicas.
3. Consultar el mapa de sedes.
4. Registrar estudiantes e iniciar/cerrar sesión.
5. Mantener y renovar la sesión autenticada.
6. Solicitar orientación y consultar el historial.
7. Gestionar solicitudes según el rol y el estado.
8. Consultar notificaciones propias.
9. Administrar usuarios y ofertas según permisos.

### 2.3 Tipos de usuario

| Perfil | Funciones |
|---|---|
| Visitante | Consulta catálogo, detalles, comparación, sedes y contenidos públicos. |
| Estudiante | Mantiene su perfil, crea y consulta sus solicitudes, revisa notificaciones propias. |
| Orientador | Consulta solicitudes disponibles, confirma y gestiona las que tiene asignadas. |
| Administrador | Administra usuarios, ofertas, importaciones y vistas administrativas. |

### 2.4 Restricciones

- Las operaciones privadas requieren JWT Bearer válido.
- El Gateway valida la firma y aplica reglas de acceso por rol.
- Las operaciones sobre solicitudes también verifican propietario, responsable y estado.
- No se deben publicar secretos, contraseñas ni tokens.
- La demostración local utiliza Docker Compose y cuentas de demostración.
- Los servicios cloud no se consideran disponibles por el solo hecho de existir configuración en el repositorio.

### 2.5 Suposiciones y dependencias

Se requiere navegador moderno, conexión de red para cargar recursos externos y Docker con Docker Compose para levantar el entorno local. El funcionamiento del mapa depende de OpenStreetMap. Las funciones privadas dependen de Gateway, servicios backend y MySQL.

**Desviación de motor de datos:** el Documento Maestro V2 contempla Oracle para el trabajo de base de datos, mientras que esta aplicación web utiliza MySQL. La pauta DSY1104 solicita conexión a una base de datos y no fija un motor. La diferencia se deja documentada y debe ser revisada y aprobada por el equipo; este ERS no presume dicha aprobación.

## 3. Requisitos específicos

### 3.1 Interfaces

- Interfaz web adaptable a escritorio, tablet y móvil.
- Formularios con etiquetas asociadas, autocompletado, validaciones y mensajes de error.
- Comunicación React → Gateway → servicio REST.
- JSON para solicitudes y respuestas; multipart/form-data para carga de archivos.
- JWT enviado mediante Authorization: Bearer.

### 3.2 Requisitos funcionales

| ID | Requisito | Criterio verificable |
|---|---|---|
| RF01 | Consultar catálogo, detalles y sedes. | El visitante obtiene listas y detalles mediante API REST. |
| RF02 | Buscar, filtrar y comparar ofertas. | La interfaz aplica filtros y presenta comparación de alternativas. |
| RF03 | Registrar estudiante e iniciar/cerrar sesión. | El registro crea usuario y el login devuelve JWT. |
| RF04 | Mantener y renovar sesión. | La aplicación recupera el perfil, renueva el token y mantiene el estado durante la sesión. |
| RF05 | Crear solicitud de orientación. | El estudiante envía oferta, motivo y fecha válida. |
| RF06 | Consultar y modificar solicitudes propias. | El estudiante consulta sus solicitudes y solo modifica las que le pertenecen. |
| RF07 | Confirmar y gestionar orientación. | El orientador asignado cambia el estado y registra resultado cuando corresponde. |
| RF08 | Consultar y marcar notificaciones propias. | El usuario autenticado solo consulta y marca sus avisos. |
| RF09 | Administrar usuarios y roles. | ADMIN crea, consulta, actualiza y elimina cuentas. |
| RF10 | Administrar ofertas académicas. | ADMIN ejecuta las cuatro operaciones CRUD sobre ofertas. |
| RF11 | Consultar y actualizar perfil. | El usuario autenticado consulta y modifica sus propios datos. |
| RF12 | Validar acceso a recursos. | El Gateway y los servicios rechazan solicitudes no autenticadas o no autorizadas. |
| RF13 | Consultar métricas e importaciones. | Los endpoints documentados exponen las operaciones del servicio correspondiente; su uso se limita al rol autorizado. |

### 3.3 Requisitos no funcionales

| ID | Requisito | Criterio |
|---|---|---|
| RNF01 | Seguridad de acceso | JWT firmado, respuestas 401/403 y reglas de rol/propiedad. |
| RNF02 | Persistencia | Los datos permanecen en MySQL después de reiniciar servicios. |
| RNF03 | Mantenibilidad | Frontend, servicios, contratos y pruebas se mantienen separados y versionados. |
| RNF04 | Portabilidad | El entorno local se levanta mediante Docker Compose. |
| RNF05 | Usabilidad | Formularios accesibles, mensajes de validación y navegación diferenciada por rol. |
| RNF06 | Compatibilidad | Interfaz adaptable y ejecutable en navegador moderno. |
| RNF07 | Verificabilidad | Pruebas unitarias, de integración, build y comprobaciones HTTP documentadas. |

No se declara un SLA de disponibilidad ni un porcentaje de cobertura que la pauta no establezca.

## 4. Modelo de datos

El backend crea seis bases lógicas: authdb, academicdb, guidancedb, notificationdb, analyticsdb e importdb.

Relaciones JPA identificadas:
- users 1:N user_roles.
- sedes 1:N ofertas_academicas.
- solicitudes_orientacion 1:N historial_solicitud.
- solicitudes_orientacion 1:N solicitud_ofertas_comparadas.
- notificaciones 1:N envios_notificacion.
- metricas 1:N puntos_metrica.
- importaciones 1:N errores_importacion.

Los identificadores ofertaId y los correos de estudiante/orientador se guardan como referencias escalares entre servicios; no son claves foráneas entre bases independientes.

## 5. Criterios de aceptación y trazabilidad

| Indicador de la pauta | Evidencia a revisar |
|---|---|
| IE1.1.1 | Estructura HTML5, CSS externo y recurso audiovisual integrado. |
| IE1.2.1 | Validaciones JavaScript, etiquetas, autocompletado y mensajes. |
| IE1.3.1 | Historial de commits y participación colaborativa. |
| IE2.1.1 | Componentes React, props, estado y Bootstrap responsive. |
| IE2.3.1 | Pruebas unitarias, configuración, mocks/espías, resultados y cobertura. |
| IE3.1.1 | Entidades, repositorios, servicios, MySQL y lógica de negocio. |
| IE3.2.1 | Endpoints CRUD y documentación Swagger. |
| IE3.2.2 | Flujo REST frontend/backend y operaciones CRUD. |
| IE3.3.1 | JWT, roles, sesiones y restricciones de acceso. |

## 6. Validación del documento

Este documento describe la copia de trabajo EFT. La aprobación del equipo, las firmas y la revisión docente deben completarse por las personas responsables.

| Validación | Nombre y firma | Fecha |
|---|---|---|
| Integrante 1 | Pendiente | Pendiente |
| Integrante 2 | Pendiente | Pendiente |
| Docente/cliente, si corresponde | Pendiente | Pendiente |
