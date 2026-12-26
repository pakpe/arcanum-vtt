---
name: sqlite-data-manager
description: "Gestión de persistencia SQLite3 con driver nativo PHP, migraciones y consultas optimizadas."
risk: low
source: project
author: metiri-helpdesk
date_added: "2026-04-22"
---

# Skill: SQLite Data Manager (Native Driver)

## Description
Gestión de persistencia relacional optimizada para SQLite3, enfocada en la integridad, el rendimiento y la simplicidad de mantenimiento mediante un solo archivo de base de datos.

## Capabilities
- **Native SQL**: Escritura de consultas optimizadas para SQLite (Soporte de `REPLACE INTO`, `INSERT OR IGNORE`, `PRAGMA`).
- **Manual Migrations**: Sistema de versiones de esquema controlado por la clase `MigrationManager.php`.
- **Relaciones & JOINs**: Consultas complejas entre ítems, carpetas y permisos con optimización de índices.
- **Cifrado en Reposo**: Integración de `EncryptionService` antes del guardado de campos sensibles (contraseñas, notas).

## Constraints
- **PROHIBIDO**: Uso de PDO (se usa el driver nativo `SQLite3` de PHP).
- **PROHIBIDO**: Uso de ORMs (Eloquent, Doctrine). El SQL se escribe a mano.
- **ESTRICTO**: No utilizar tipos de datos no soportados directamente (como ENUM), usar TEXT o INTEGER con validación.
- **ESTRICTO**: Manejo manual de duplicados eliminando registros antiguos antes de nuevos inserts si el esquema lo requiere.

## Technical Context
- **Archivo DB**: Ubicado en `data/metirist.db` (o el nombre definido en config).
- **Conexión**: Gestionada por la clase `Database.php` (Singleton) que extiende de `SQLite3`.
- **Seguridad**: Uso de sentencias preparadas (`$db->prepare`) y `bindValue` para prevenir SQL Injection.

## Error Handling Standards
- Validar siempre el retorno de `prepare()` y `execute()`.
- Capturar excepciones de "Database Locked" o errores de sintaxis en `try-catch`.
- Reportar fallos de BD con códigos 500 y mensajes controlados mediante `jsonResponse`.

## Onboarding Checklist
1. Leer `app/services/MigrationManager.php` para conocer el esquema completo.
2. Validar que la ruta `data/` tenga permisos de escritura (especialmente en entornos Linux/www-data).
3. Entender la diferencia entre la tabla core `items` y las tablas de detalle (`item_logins`, `item_vpns`, etc.).
