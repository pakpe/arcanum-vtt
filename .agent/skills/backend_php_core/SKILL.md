---
name: backend-php-core
description: "Arquitectura backend en PHP nativo (sin frameworks), con ruteo manual, controladores y API JSON."
risk: low
source: project
author: metiri-helpdesk
date_added: "2026-04-22"
---

# Skill: Backend PHP Core (Vanilla Architecture)

## Description
Gestión de la lógica de servidor, ruteo de API y controladores de negocio utilizando PHP 8.3 nativo. Esta skill se centra en mantener un sistema ligero, seguro y desacoplado de frameworks externos.

## Capabilities
- **Routing Manual**: Gestión de peticiones a través de un Front Controller (`index.php`) y reglas de reescritura en `.htaccess`.
- **Controladores OOP**: Implementación de lógica en clases que heredan de `Controller.php`.
- **Gestión de Sesiones**: Control de autenticación basado en `$_SESSION` configurado con flags de seguridad (HttpOnly, SameSite, Secure) y validación de tokens `X-API-TOKEN`.

- **Middlewares Nativos**: Validación de permisos (`can`, `requirePermission`) integrada en el flujo del constructor.
- **API RESTful**: Generación de respuestas JSON consistentes mediante el método `jsonResponse`.
- **Evasión de Firewalls (WAF)**: Lógica de decodificación Base64 (prefijo `b64:`) para procesar datos de transporte "ofuscados" por el frontend.
- **Ordenamiento Estricto**: Soporte obligatorio de parámetros `sort` y `order` en endpoints de listado, con validación de columnas permitidas (*whitelist*) para prevenir inyecciones.

## Constraints
- **PROHIBIDO**: Uso de frameworks (Laravel, Symfony, Slim).
- **PROHIBIDO**: Instalación de paquetes vía Composer para tareas que PHP nativo pueda resolver.
- **ESTRICTO**: Uso de tipos en argumentos y retornos siempre que sea posible.
- **ESTRICTO**: No emitir ninguna salida (echo/print) antes de las cabeceras, excepto a través de `jsonResponse`.

## Technical Context
- **Ubicación Core**: `app/controllers/` (Lógica de negocio), `app/services/` (Servicios especializados).
- **Clase Base**: `Controller.php` (Provee DB, Config y Auth).
- **Autocarga**: Uso de `require_once` manual o spl_autoload (consultar `index.php`).
- **Nomenclatura**: CamelCase para clases y métodos (`ItemController::listItems`).

## Error Handling Standards
- No exponer errores internos de PHP en producción (`display_errors = 0`).
- Usar bloques `try-catch` en puntos críticos de la API.
- Reportar errores al cliente usando `jsonResponse(['error' => 'Mensaje legible'], code)`.
- Registrar fallos técnicos detallados mediante `error_log()`.

## Onboarding Checklist
1. Leer `app/controllers/Controller.php` para entender el ciclo de vida de una petición.
2. Verificar el archivo `.htaccess` para entender cómo se mapean las URLs a la API.
3. Validar la configuración de `app_key` en `config/app.php` antes de usar servicios de cifrado.
