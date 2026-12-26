---
name: pwa-implementation-standards
description: "Estandarización PWA instalable con manifest, service worker y caché resiliente."
risk: low
source: project
author: metiri-helpdesk
date_added: "2026-04-22"
---

# Skill: Progressive Web App (PWA) Implementation

## Description
Estandarización de la aplicación como Progressive Web App para permitir su instalación nativa, funcionamiento en modo standalone y gestión de caché resiliente en dispositivos móviles y de escritorio.

## Capabilities
- **Native Installation**: Configuración de `manifest.json` para permitir la instalación en Android, iOS (Safari) y navegadores de escritorio (Chrome/Edge/Brave).
- **Service Worker Management**: Ciclo de vida del Service Worker (`sw.js`) para interceptación de peticiones y estrategias de caché offline.
- **Standalone Experience**: Configuración de UI para ocultar elementos de navegación del navegador y usar el color de tema definido.
- **Background Synchronization**: Capacidad básica de manejo de eventos en segundo plano y notificaciones push (si se requiere).
- **Asset Caching**: Cacheo selectivo de fuentes, iconos y scripts core para carga instantánea.

## Constraints
- **PROHIBIDO**: Referenciar el `manifest.json` con rutas absolutas; usar `./manifest.json` para soportar despliegues en subdirectorios.
- **ESTRICTO**: Todo Service Worker debe incluir un evento `fetch` válido para cumplir con los criterios de instalabilidad de Chrome.
- **ESTRICTO**: Los iconos definidos en el manifiesto deben existir físicamente en tamaños `192x192` y `512x512` y tener el propósito `any maskable`.

## Technical Context
- **Manifiesto**: `public/manifest.json`.
- **Service Worker**: `public/sw.js`.
- **Registro**: Bloque JavaScript de registro en el pie de página (`window.addEventListener('load', ...)`).

## Error Handling Standards
- Manejar errores de registro del Service Worker con un `console.warn` para no bloquear el hilo principal de la UI.
- Implementar una estrategia de "Network First" o "Stale-While-Revalidate" para evitar que el usuario trabaje con datos de API obsoletos por culpa del caché.

## Onboarding Checklist
1. Verificar que el servidor sirve bajo **HTTPS** (o localhost) para que el navegador habilite las APIs de PWA.
2. Comprobar que el `theme-color` en el HTML coincide con el definido en el `manifest.json`.
3. Validar que los iconos de la PWA no tengan transparencias excesivas si se marcan como `maskable`.
4. Al actualizar la versión de la app, incrementar el nombre del caché en `sw.js` para forzar la actualización de los assets en el cliente.
