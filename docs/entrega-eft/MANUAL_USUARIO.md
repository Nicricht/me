# Manual de usuario — EduBío 360

**Versión:** 3.3, copia de trabajo EFT  
**Fecha:** 14/12/2026  
**Público:** visitantes, estudiantes, orientadores y administradores.

> Este manual corresponde a la copia local del repositorio Nicricht/me, rama eft-dsy1104-final. No utilice una URL AWS temporal de documentos anteriores.

## 1. Propósito

Explicar cómo acceder a EduBío 360 y utilizar sus funciones principales según el perfil de usuario. La aplicación permite explorar alternativas de educación superior, comparar ofertas, consultar sedes y gestionar solicitudes de orientación.

## 2. Requisitos del sistema

- Computador con Windows, macOS o Linux.
- Navegador actualizado (Chrome, Edge o Firefox).
- Docker Desktop con Docker Compose.
- Conexión a Internet para recursos externos como cartografía y video.

El usuario final no necesita instalar Java ni Node.js cuando accede a la versión local levantada mediante los scripts incluidos.

## 3. Instalación y configuración local

### Windows

1. Descargue el ZIP del proyecto de trabajo y descomprímalo.
2. Instale e inicie Docker Desktop.
3. Abra la carpeta raíz del proyecto.
4. Ejecute INICIAR_DUOC.bat.
5. Espere a que el script compruebe los tres perfiles, el frontend y los contratos Swagger.

### Linux, macOS o Codespaces

Desde la carpeta raíz ejecute:

~~~bash
bash backend/iniciar-duoc.sh
~~~

Para ejecutar la comprobación CRUD y de permisos:

~~~bash
bash backend/verificar-duoc.sh
~~~

### Direcciones locales

| Recurso | Dirección |
|---|---|
| Frontend | http://localhost:8088 |
| API Gateway | http://localhost:8080 |
| Swagger UI | http://localhost:8080/swagger-ui/index.html |
| Contrato Auth | http://localhost:8080/openapi/auth |
| Contrato Academic | http://localhost:8080/openapi/academic |
| Contrato Guidance | http://localhost:8080/openapi/guidance |
| Contrato Notification | http://localhost:8080/openapi/notification |
| Contrato Analytics | http://localhost:8080/openapi/analytics |
| Contrato Import | http://localhost:8080/openapi/import |

En Codespaces se deben utilizar las URL de reenvío de puertos que muestra el entorno.

## 4. Inicio de sesión

La instalación local de demostración habilita tres cuentas:

| Perfil | Correo |
|---|---|
| Administrador | admin@duoc.cl |
| Estudiante | estudiante@duoc.cl |
| Orientador | orientador@duoc.cl |

La contraseña local predeterminada del script es DuocDemo2026!. El operador puede definir EDUBIO_DEMO_PASSWORD antes de iniciar los servicios. Estas cuentas son exclusivamente para demostración local; no se deben utilizar contraseñas reales.

Para iniciar sesión:
1. Abra el frontend.
2. Seleccione Iniciar sesión.
3. Ingrese correo y contraseña de la cuenta de prueba.
4. Pulse Ingresar.
5. El sistema dirige al panel correspondiente al rol.

Para salir, utilice la opción Salir del menú.

## 5. Funciones para visitantes

### 5.1 Explorar carreras

1. Abra Carreras.
2. Revise el listado de ofertas académicas.
3. Utilice el buscador por texto.
4. Seleccione área o comuna para filtrar.
5. Abra Ver detalle para consultar una oferta.

### 5.2 Comparar alternativas

1. Seleccione Agregar a comparar en las tarjetas.
2. Incorpore alternativas compatibles.
3. Abra Comparar.
4. Revise arancel, matrícula, modalidad, jornada y duración.
5. Quite las alternativas que ya no desea comparar.

El comparador limita la selección a tres ofertas compatibles.

### 5.3 Consultar sedes y mapa

1. Abra Mapa.
2. Seleccione la sede o comuna disponible.
3. Revise la ubicación mostrada por el mapa externo.
4. Si el servicio cartográfico no responde, vuelva a intentar con conexión a Internet.

## 6. Funciones del estudiante

### 6.1 Solicitar orientación

1. Inicie sesión como estudiante.
2. Abra Mi panel.
3. Seleccione Solicitar orientación.
4. Elija la oferta académica.
5. Escriba el motivo de la consulta.
6. Seleccione una fecha válida.
7. Envíe la solicitud.
8. Revise la confirmación en pantalla.

### 6.2 Consultar solicitudes

1. Abra Mis solicitudes.
2. Revise estado, fecha e historial.
3. Si el estado lo permite, utilice reprogramar o cancelar.
4. El sistema solo permite modificar solicitudes propias.

### 6.3 Notificaciones y perfil

- En Notificaciones consulte los avisos asociados a su cuenta.
- Utilice Marcar como leídas para actualizar su estado.
- En Mi perfil revise o actualice sus datos personales.

## 7. Funciones del orientador

1. Inicie sesión con la cuenta de orientador.
2. Abra Mi panel.
3. Entre en Solicitudes disponibles.
4. Seleccione una solicitud pendiente o reprogramada.
5. Confirme la solicitud para asignarla.
6. Abra la solicitud asignada y registre el estado, fecha, observación y resultado cuando corresponda.
7. Consulte el historial de orientaciones.

El backend valida que el orientador autenticado sea el responsable de la solicitud que intenta gestionar.

## 8. Funciones del administrador

### 8.1 Administración de ofertas

1. Inicie sesión como administrador.
2. Abra Administrar ofertas.
3. Seleccione Nueva oferta para crear un registro.
4. Complete los datos y guarde.
5. Utilice Editar para modificar una oferta.
6. Utilice Eliminar para retirar un registro.

### 8.2 Administración de usuarios

1. Abra Administrar usuarios.
2. Seleccione Nuevo usuario.
3. Ingrese correo, contraseña y perfil.
4. Defina rol y estado.
5. Guarde el registro.
6. Para modificarlo, seleccione Editar.
7. Para retirar una cuenta, utilice Eliminar.

Los roles disponibles son STUDENT, ORIENTADOR y ADMIN.

### 8.3 Solicitudes e importaciones

El administrador puede consultar solicitudes generales y utilizar las funciones administrativas de importación habilitadas por el backend.

## 9. Seguridad y sesiones

- Las rutas privadas requieren autenticación.
- El frontend comprueba el perfil antes de mostrar paneles.
- El Gateway valida el JWT y el rol.
- El backend vuelve a comprobar permisos y propiedad de las solicitudes.
- Ante token ausente o inválido, la API responde 401.
- Ante rol o permiso insuficiente, la API responde 403.
- Al caducar la sesión, vuelva a iniciar sesión si no puede renovarse el token.

## 10. Solución de problemas

| Problema | Acción |
|---|---|
| El frontend no abre | Compruebe Docker Desktop y el puerto 8088. |
| La API no responde | Compruebe el puerto 8080 y el estado de los contenedores. |
| Login rechazado | Verifique correo, contraseña y que los servicios estén saludables. |
| Swagger no carga | Abra /swagger-ui/index.html en el Gateway. |
| Mapa sin contenido | Compruebe conexión a Internet y vuelva a cargar. |
| Acceso denegado | Confirme que utiliza el perfil autorizado para esa función. |

## 11. Evidencia visual

La versión anterior del manual adjunto contiene 26 capturas reales de la interfaz. Antes de entregar una edición final, el equipo debe contrastar cada captura con esta rama de trabajo y reemplazar las que difieran. No se deben fabricar capturas ni presentar imágenes de una versión distinta como si fueran de esta ejecución.
