---
name: system-deployment-updates
description: "Flujo de despliegue y actualizaciones con ZIP, migraciones controladas y validaciones de seguridad."
risk: medium
source: project
author: metiri-helpdesk
date_added: "2026-04-22"
---

# Skill: System Deployment & Updates

## Description
Gestión del ciclo de vida de la aplicación, incluyendo migraciones automáticas de base de datos, sistema de respaldos y despliegue de paquetes de actualización mediante ZIP.

## Capabilities
- **Database Migrations**: Ejecución automática de cambios de esquema mediante `MigrationManager.php`. Seguimiento en tabla `_migrations`.
- **Package Deployment**: Procesamiento de archivos `.zip` con detección de carpetas raíz y normalización de rutas (Conversión de `\` de Windows a `/` de Linux).
- **Resilient Extraction**: Extracción archivo por archivo para detectar fallos de escritura individuales y evitar la corrupción del sistema.
- **Cache Management**: Reinicio automático de OPcache (`opcache_reset`) para garantizar que los cambios en archivos PHP se reflejen de inmediato en Linux.
- **Safety Checks**: Protección contra sobreescritura accidental de la base de datos (`.db`) y validación de versiones (Upgrade, Downgrade o Reinstalls).

## Constraints
- **PROHIBIDO**: Ejecutar migraciones manuales vía consola; siempre deben registrarse en `MigrationManager` para que se apliquen en todos los entornos.
- **ESTRICTO**: Todo paquete de actualización debe ser un `.zip` que contenga el `public/manifest.json` en su raíz o primer nivel.
- **ESTRICTO**: No eliminar archivos antes de validar que el ZIP es íntegro.

## Technical Context
- **Migration Engine**: Clase `MigrationManager` ejecutada en el constructor de `Controller.php`.
- **Destino del Update**: La raíz del documento (`documentRoot`) definida por `realpath(__DIR__ . '/../../')`.
- **Log de Actualización**: Consola visual en el dashboard vinculada a la API `api/system/update`.

## Error Handling Standards
- Si una extracción falla, reportar el archivo exacto con error de permisos.
- Si una migración falla, realizar un `ROLLBACK` de la transacción y registrar el error en `logs/`.
- En caso de error de "Unexpected end of JSON input" durante el despliegue, verificar buffers de salida y límites de memoria de PHP.

## Onboarding Checklist
1. Al agregar una tabla nueva, añadir un método en `MigrationManager` e incrementar la versión en el array `$migrations`.
2. Verificar que el usuario `www-data` (Linux) tenga propiedad de las carpetas antes de iniciar un despliegue masivo.
3. Asegurar que `opcache.enable` esté configurado si se requiere despliegue instantáneo en servidores productivos.
