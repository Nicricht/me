# me

Copia independiente de EduBío360 para aprendizaje y mejoras posteriores a la entrega. Los repositorios académicos originales son de solo lectura y no deben modificarse.

Base: backend `f735233beb82847a59e4418ad6329a654f574976` y frontend `1cb471aaa416a3cf346a40c536506fdbf7dc605a`.

## Ejecutar localmente

Usar una máquina o entorno Docker exclusivo para esta copia. No ejecutar junto a EduBío360 original: la configuración histórica contiene nombres de contenedor y puertos coincidentes. No ejecutar scripts AWS copiados; son referencias de la versión anterior, no despliegues habilitados para me.

```bash
cd backend
docker compose up -d --build
```

Compose inicia tambien React en http://localhost:8088 y crea las tres cuentas ficticias de la seccion Duoc. Compose asigna automáticamente el nombre `me`. El Dockerfile utiliza el mirror público de Google para Maven Central, conserva una caché de dependencias y comparte una compilación Maven entre los servicios; la primera construcción todavía requiere conexión a los repositorios de imágenes y paquetes. En Windows con PowerShell que impide ejecutar npm.ps1, usar `npm.cmd` con los mismos argumentos. Se requiere Docker Desktop iniciado; Node, Java y MySQL se ejecutan en contenedores. No instalar MySQL ni Maven manualmente. La API está en el puerto 8080. No usar `down -v` para detener un entorno con datos que se desea conservar.

## Persistencia

Cada uno de los seis servicios MySQL aplica su propia migración V1 al iniciar. Hibernate valida el esquema, no lo modifica. H2 conserva su comportamiento de pruebas; Flyway está deshabilitado fuera del perfil MySQL. Las migraciones están en `src/main/resources/db/migration/mysql`.

Para bases nuevas no hace falta configuración adicional. No reutilizar volúmenes ni credenciales de la entrega académica. Para una base existente, hacer primero respaldo y restaurarlo en un entorno aislado; comprobar que su estructura coincide con V1 (tablas, columnas, tipos, nulabilidad, claves e índices). Por defecto Flyway rechaza una base no vacía sin historial. Solo si el esquema existente corresponde a V1, habilitar explícitamente `DB_BASELINE_ON_MIGRATE=true` en el entorno del servicio para registrar la versión 1 sin ejecutar su DDL; volver a deshabilitarlo después. Si no coincide, crear una migración de actualización específica antes de adoptar el esquema. No borrar registros ni ejecutar clean.

La validación automatizada del repositorio me prueba Maven, Docker Compose, CRUD, JWT, Postman, historial de migraciones, reinicio y frontend. No utiliza AWS ni secretos de la entrega anterior. No garantiza por sí sola la actualización de bases de datos antiguas desconocidas.

## Demostración Fullstack en Duoc (solo entorno privado)

En Windows, abre Docker Desktop (motor Linux) y ejecuta `INICIAR_DUOC.bat` desde la raíz del clon de **Nicricht/me**. El script usa la clave de demostración predeterminada (sin pedir datos), inicia los diez servicios backend y el contenedor frontend, espera healthchecks, verifica los tres logins reales y los seis contratos Swagger y abre ambas páginas. No requiere instalar Node, Java, Maven ni MySQL en Windows. La primera construcción requiere Internet y espacio de disco; conviene probarla antes de la evaluación. Para Linux/Codespaces, desde la raíz: `bash backend/iniciar-duoc.sh` (requiere curl y jq).

| Rol | Cuenta local |
| --- | --- |
| Administrador | admin@duoc.cl |
| Estudiante | estudiante@duoc.cl |
| Orientador | orientador@duoc.cl |

**Contraseña común de demostración: `DuocDemo2026!`.** Se trata de una clave pública ficticia, solo para esta copia aislada. Con `docker compose up -d --build` se crean automáticamente las tres cuentas, mediante UserService con hash de contraseña; no se sobrescriben cuentas ya existentes. Si una cuenta existía con otra clave o rol, el script informa del fallo de verificación, sin modificarla. Se puede personalizar la clave mediante EDUBIO_DEMO_PASSWORD o desactivar la creación con EDUBIO_DEMO_ENABLED=false. No se activa fuera del perfil mysql ni fuera de la configuración local. No exponer los puertos a una red pública; en Codespaces mantenerlos privados. No usar credenciales personales.

- React: http://localhost:8088
- Swagger: http://localhost:8080/swagger-ui/index.html
- Health: http://localhost:8080/actuator/health
- Detener: desde backend, `docker compose stop` (conserva datos). Para volver a iniciar ejecutar el script o docker compose up -d.

Descargar el ZIP de esta rama, extraerlo y abrir INICIAR_DUOC.bat también funciona, sin necesidad de Git instalado. En Swagger elegir Auth Service, ejecutar POST /api/auth/login y copiar el JWT sin el prefijo Bearer. Elegir Academic Service y Authorize. Usar un registro temporal para POST (201), GET (200), PUT (200), DELETE (204), GET del mismo ID (404). Sin JWT se espera 401; con rol STUDENT en operaciones administrativas, 403. No mostrar el token completo en capturas. En el navegador comprobar inicio de sesión, recarga, panel por rol y acceso denegado. Los healthchecks no sustituyen estas pruebas de integración.
