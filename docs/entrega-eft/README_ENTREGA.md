# Entrega EFT DSY1104 — EduBío 360

Esta carpeta reúne la documentación de la copia de trabajo destinada a la Evaluación Final Transversal DSY1104.

**Repositorio de trabajo:** https://github.com/Nicricht/me  
**Rama:** eft-dsy1104-final  
**Importante:** esta rama no modifica los repositorios oficiales edubio360-frontend ni edubio360-backend.

## Los nueve entregables

| N.º | Entregable | Ubicación o acceso |
|---:|---|---|
| 1 | Enlace GitHub frontend | https://github.com/Nicricht/me/tree/eft-dsy1104-final/frontend |
| 2 | Enlace GitHub backend | https://github.com/Nicricht/me/tree/eft-dsy1104-final/backend |
| 3 | ZIP frontend | Artefacto entregables-eft-dsy1104 del workflow Validacion Duoc me |
| 4 | ZIP backend | Artefacto entregables-eft-dsy1104 del workflow Validacion Duoc me |
| 5 | ERS | ERS_EDUBIO360_EFT.md |
| 6 | Manual de usuario | MANUAL_USUARIO.md; contrastar con las capturas reales del PDF de manual |
| 7 | Documento de cobertura | INFORME_TESTING_FRONTEND.md y artefacto cobertura-frontend-eft |
| 8 | Documentación de APIs | ANEXO3_INVENTARIO_APIS.md |
| 9 | Documento APIs e Integración | ANEXO2_APIS_INTEGRACION.md |

## Validación automatizada

El workflow Validacion Duoc me se ejecuta en la rama eft-dsy1104-final y realiza:
- Pruebas Vitest y reporte de cobertura.
- Pruebas Jasmine ejecutadas con Karma en Chrome Headless.
- Build de producción y construcción Docker del frontend.
- Pruebas Maven de autenticación.
- Inicio del entorno completo con Docker Compose.
- Verificación de los tres perfiles, CRUD, permisos, MySQL y proxy frontend.
- Reinicio de autenticación y comprobación de persistencia.
- Empaquetado de frontend, backend y documentación en ZIP separados.

Los ZIP se consideran listos para descarga solo cuando el job de empaquetado aparece aprobado y el artefacto está publicado.

## Ejecución local

En Windows, ejecutar INICIAR_DUOC.bat desde la raíz. En Linux/macOS:

~~~bash
bash backend/iniciar-duoc.sh
bash backend/verificar-duoc.sh
~~~

Frontend: http://localhost:8088  
Swagger: http://localhost:8080/swagger-ui/index.html

## Pendientes humanos que no se deben inventar

- Revisar y firmar el ERS.
- Confirmar con el docente la aceptación de Jasmine/Karma como solución adicional y conservar Vitest.
- Revisar que las capturas del manual correspondan a la versión final.
- Verificar que la documentación y los ZIP correspondan al mismo commit.
- Presentar la demostración y explicación individual de cada integrante.

Una ejecución CI aprobada acredita únicamente los pasos que realmente ejecutó; no sustituye la defensa individual ni las firmas del equipo.
