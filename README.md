# me

Copia independiente de EduBío360 para aprendizaje y mejoras posteriores a la entrega. Los repositorios académicos originales son de solo lectura y no deben modificarse.

Base: backend `f735233beb82847a59e4418ad6329a654f574976` y frontend `1cb471aaa416a3cf346a40c536506fdbf7dc605a`.

## Ejecutar localmente

Usar una máquina o entorno Docker exclusivo para esta copia. No ejecutar junto a EduBío360 original: la configuración histórica contiene nombres de contenedor y puertos coincidentes. No ejecutar scripts AWS copiados; son referencias de la versión anterior, no despliegues habilitados para me.

```bash
cd backend
docker compose up -d --build
```

En otra terminal, desde frontend: `npm ci` y `npm run dev`. Abrir http://localhost:5173. Compose asigna automáticamente el nombre `me`. El Dockerfile utiliza el mirror público de Google para Maven Central, conserva una caché de dependencias y comparte una compilación Maven entre los servicios; la primera construcción todavía requiere conexión a los repositorios de imágenes y paquetes. En Windows con PowerShell que impide ejecutar npm.ps1, usar `npm.cmd` con los mismos argumentos. Se requiere Docker Desktop iniciado y Node.js 22. No instalar MySQL ni Maven manualmente. La API está en el puerto 8080. No usar `down -v` para detener un entorno con datos que se desea conservar.

## Persistencia

Cada uno de los seis servicios MySQL aplica su propia migración V1 al iniciar. Hibernate valida el esquema, no lo modifica. H2 conserva su comportamiento de pruebas; Flyway está deshabilitado fuera del perfil MySQL. Las migraciones están en `src/main/resources/db/migration/mysql`.

Para bases nuevas no hace falta configuración adicional. No reutilizar volúmenes ni credenciales de la entrega académica. Para una base existente, hacer primero respaldo y restaurarlo en un entorno aislado; comprobar que su estructura coincide con V1 (tablas, columnas, tipos, nulabilidad, claves e índices). Por defecto Flyway rechaza una base no vacía sin historial. Solo si el esquema existente corresponde a V1, habilitar explícitamente `DB_BASELINE_ON_MIGRATE=true` en el entorno del servicio para registrar la versión 1 sin ejecutar su DDL; volver a deshabilitarlo después. Si no coincide, crear una migración de actualización específica antes de adoptar el esquema. No borrar registros ni ejecutar clean.

La validación automatizada del repositorio me prueba Maven, Docker Compose, CRUD, JWT, Postman, historial de migraciones, reinicio y frontend. No utiliza AWS ni secretos de la entrega anterior. No garantiza por sí sola la actualización de bases de datos antiguas desconocidas.
