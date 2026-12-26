---
name: frontend-vanillajs-dom
description: "Desarrollo frontend con Vanilla JS y APIs nativas del navegador, sin frameworks externos."
risk: low
source: project
author: metiri-helpdesk
date_added: "2026-04-22"
---

# Skill: Frontend VanillaJS & DOM

## Description
Desarrollo de interfaces dinámicas, reactividad y comunicación asíncrona utilizando únicamente el estándar ECMAScript 6+ y APIs nativas del navegador.

## Capabilities
- **DOM Manipulation**: Creación y actualización de elementos mediante `document.querySelector`, `innerHTML` y `Template Literals`.
- **Material Icons**: Uso consistente de la iconografía oficial mediante clases `.material-icons` con activos locales.
- **Fetch API**: Comunicación asíncrona con el backend con manejo de errores y estados de carga.
- **UI Reactivity**: Manejo de estado local sin frameworks (uso de variables globales controladas o objetos de estado).
- **Theming Dinámico**: Manipulación de variables CSS (`--primary`, `--bg`) en tiempo real.
- **Event Delegation**: Gestión eficiente de eventos en listas dinámicas (ej: drag & drop en el dashboard).
- **Transporte Base64 Seguro**: Codificación de parámetros conflictivos (URIs con IPs, patrones de sistema) con el prefijo `b64:` para evitar falsos positivos de WAF (ModSecurity).
- **Tablas Dinámicas**: Implementación obligatoria de sorting por columnas (iconografía `unfold_more`) en todas las tablas de gestión de datos.
- **Búsqueda Inteligente**: Uso de técnicas de *Debounce* (500ms) en inputs de búsqueda para evitar peticiones redundantes al backend.

## Constraints
- **PROHIBIDO**: React, Vue, jQuery o cualquier librería de componentes externa.
- **PROHIBIDO**: Librerías de utilidades como Lodash o Axios.
- **ESTRICTO**: Los estilos deben ser Vanilla CSS, priorizando variables para consistencia.
- **ESTRICTO**: No usar CDNs. Todos los recursos (fuentes, iconos, scripts) deben ser locales.

## Technical Context
- **Scripts**: Ubicados mayormente al final de las vistas en `app/views/` o en `public/assets/js/`.
- **Comunicación**: Peticiones a `api/[endpoint]` usando `encodeURIComponent` para parámetros y `res.json()` para parseo.
- **PWA Ready**: El código debe considerar el Service Worker (`sw.js`) y la instalación tipo standalone.

## Error Handling Standards
- Capturar fallos de red en `fetch` mediante bloques `catch`.
- Validar siempre `if (!res.ok)` antes de procesar el JSON.
- Mostrar errores al usuario mediante el sistema de Toasts nativo (`showToast()`).
- Registrar errores detallados en la consola del navegador (`console.error`).

## Onboarding Checklist
1. Revisar `app/views/dashboard.php` para entender el flujo principal de carga de registros.
2. Localizar la implementación de `showToast` y los modales para mantener la unidad visual.
3. Verificar el uso de `localStorage` para persistencia de preferencias (tema, filtros).
