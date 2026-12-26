---
name: security-and-hardening
description: "Prácticas de hardening del sistema y mitigación OWASP para backend y capa HTTP."
risk: medium
source: project
author: metiri-helpdesk
date_added: "2026-04-22"
---

# Skill: Security & System Hardening

## Description
Marco de seguridad integral de la aplicación, enfocado en el cifrado de grado militar (AES-256-GCM), la protección del entorno de ejecución y la mitigación de vulnerabilidades OWASP.

## Capabilities
- **Advanced Encryption**: Uso de AES-256-GCM para datos en reposo, con vectores de inicialización (IV) únicos y etiquetas de autenticación (Tag) para prevenir manipulaciones.
- **Server Hardening**: Configuración de `.htaccess` para restringir el acceso a directorios sensibles (`app/`, `config/`, `logs/`, `dev/`) y deshabilitar el listado de directorios.
- **SQL Injection Prevention**: Uso obligatorio de sentencias preparadas y tipado estricto de parámetros en todas las interacciones con SQLite3.
- **XSS Mitigation**: Sanitización de salidas y configuraciones de cabeceras de seguridad (`X-Content-Type-Options`, `X-Frame-Options`, `X-XSS-Protection`).
- **RBAC (Role-Based Access Control)**: Control granular de acciones basado en permisos definidos en la base de datos para cada rol (Admin, User).
- **Auditoría de Brechas**: Integración de comprobaciones contra HIBP y cálculo de entropía de contraseñas.
- **Secure Session Management**: Configuración obligatoria de cookies con flags `HttpOnly`, `SameSite=Lax` y `Secure` (detectando HTTPS directo y vía proxies `X-Forwarded-Proto`) para todas las sesiones.
- **HSTS Standard**: Implementación obligatoria de `Strict-Transport-Security` para forzar conexiones HTTPS, preferiblemente gestionada en el punto de entrada de la infraestructura (Nginx Proxy Manager / Load Balancer).
- **Content Security Policy (CSP)**: Uso de cabeceras CSP para restringir la carga de recursos (JS, CSS, Imágenes) únicamente al origen local ('self'), bloqueando fuentes externas no autorizadas.
- **WAF Bypass (ModSecurity Compliance)**: Uso de codificación Base64 en el transporte (prefijo `b64:`) para evitar falsos positivos de reglas RFI en campos que contienen IPs (`uri`) o patrones complejos.





## Constraints
- **PROHIBIDO**: Almacenar contraseñas o notas en texto plano.
- **PROHIBIDO**: Deshabilitar el archivo `.htaccess` o exponer el directorio raíz sin pasar por `/public`.
- **ESTRICTO**: Todas las conexiones deben manejarse bajo HTTPS en entornos productivos.
- **ESTRICTO**: Las sesiones deben iniciarse con `HttpOnly=1`, `UseOnlyCookies=1` y `SameSite=Lax` por defecto.
- **ESTRICTO**: El `app_key` del sistema debe ser único y nunca debe compartirse ni subirse a repositorios públicos desprotegidos.
- **ESTRICTO**: Evitar cabeceras HSTS duplicadas; solo un componente de la pila tecnológica debe emitir la cabecera `Strict-Transport-Security`.
- **ESTRICTO**: Toda respuesta HTTP debe incluir una cabecera `Content-Security-Policy` válida que bloquee `object-src` y restrinja `default-src`.




## Technical Context
- **Encryption Service**: `app/services/EncryptionService.php`.
- **Access Control**: Métodos `can()` y `requirePermission()` en `Controller.php`.
- **Security Headers**: Definidos en el método `jsonResponse` y en el `.htaccess` de la carpeta pública.
- **HTTPS Detection**: Uso de lógica multinivel para detectar SSL (directo, puerto 443 o cabeceras `X-Forwarded-Proto`).


## Error Handling Standards
- **Silent Failures para Auth**: No indicar si falló el usuario o la contraseña específicamente para evitar ataques de enumeración.
- **Zero Exposure**: Nunca devolver el `password_hash` del usuario en respuestas de la API.
- **Log Seguros**: No registrar datos sensibles (tokens, contraseñas) en los archivos de log incluso en modo debug.

## Onboarding Checklist
1. Validar que el archivo `.htaccess` en la raíz esté bloqueando el acceso a archivos `.db` y `.env`.
2. Verificar que cualquier consulta nueva use `$db->prepare`.
3. Revisar que la lógica de sesiones incluya la expiración automática y la regeneración de ID tras el login.
4. Asegurar que `session_start()` sea precedido por los flags `ini_set` de seguridad para cookies y la lógica de detección de HTTPS para proxies.
5. Verificar mediante herramientas externas (como OWASP ZAP) que no existan cabeceras de seguridad duplicadas (HSTS).


