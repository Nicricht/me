# Informe de pruebas unitarias y cobertura — EduBío 360

**Asignatura:** DSY1104 — Desarrollo Full Stack II  
**Versión:** 3.3, copia de trabajo EFT  
**Fecha:** 14/12/2026

## 1. Objetivo

Comprobar componentes, propiedades, estado, eventos, validaciones, filtros, servicios y comportamiento de formularios del frontend. La cobertura se obtiene desde una ejecución reproducible y no se reemplaza por porcentajes históricos.

## 2. Herramientas

| Herramienta | Uso |
|---|---|
| Vitest | Ejecución de las pruebas unitarias existentes. |
| React Testing Library | Renderizado y consulta accesible de componentes. |
| jsdom | Entorno DOM para Vitest. |
| Jasmine | Framework BDD para las nuevas pruebas de formulario. |
| Karma | Ejecución de las pruebas Jasmine en Chrome Headless. |
| GitHub Actions | Automatización y conservación de reportes. |

## 3. Inventario de pruebas

La copia de frontend contiene 20 archivos de pruebas Vitest en el commit base de esta rama. Se agrega un test de navegación para el recurso audiovisual y un archivo de pruebas Jasmine/Karma para FormField y UsuarioForm.

Las pruebas Jasmine/Karma comprueban:
1. Asociación label/input, valor controlado y evento onChange.
2. Exposición accesible de mensajes de error mediante ARIA.
3. Rechazo de envío cuando faltan campos obligatorios.
4. Actualización de estado y entrega de datos válidos al callback onSave.

## 4. Comandos de ejecución

Desde la carpeta frontend:

~~~bash
npm ci
npm run test:coverage
npm run test:jasmine
npm run build
~~~

## 5. Reportes

- Vitest genera coverage/index.html.
- El resumen cuantitativo se obtiene desde coverage/coverage-summary.json cuando el proveedor v8 está habilitado.
- GitHub Actions publica el reporte como artefacto cobertura-frontend-eft.
- El workflow también publica los ZIP separados de frontend y backend cuando los jobs frontend y backend terminan correctamente.

## 6. Resultados

| Métrica | Resultado EFT |
|---|---|
| Pruebas Vitest | Pendiente de ejecución en la rama EFT |
| Pruebas Jasmine/Karma | Pendiente de ejecución en la rama EFT |
| Líneas | Se completa desde el reporte generado |
| Ramas | Se completa desde el reporte generado |
| Funciones | Se completa desde el reporte generado |
| Build de producción | Pendiente de ejecución en la rama EFT |

Los porcentajes de los informes EP2 son históricos y no se presentan como resultados de esta versión. La pauta DSY1104 solicita explicar el proceso de testeo, pero no fija un porcentaje mínimo de cobertura; no se debe confundir cumplimiento de la pauta con 100% de cobertura de código.

## 7. Criterios de aceptación

- Las pruebas deben terminar sin fallos.
- Debe existir evidencia de configuración, ejecución y reporte.
- Los casos deben comprobar resultados esperados y condiciones de error.
- La cobertura debe corresponder al commit y ZIP entregados.
- Los reportes no deben mezclarse con resultados de versiones anteriores.
