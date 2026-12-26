---
name: assets-management
description: "Gestión de activos estáticos locales (fuentes, iconos e imágenes) para operación offline-first sin CDNs."
risk: low
source: project
author: metiri-helpdesk
date_added: "2026-04-22"
---

# Skill: Assets & Typography Management

## Description
Gestión de activos estáticos (fuentes, iconos e imágenes) garantizando la total independencia de servicios externos (Offline-First).

## Capabilities
- **Typography Integration**: Carga de fuentes mediante `@font-face` apuntando a recursos locales en `public/assets/fonts/`.
- **System Icons**: Uso y extensión de la librería **Material Icons** servida localmente.
- **Image Handling**: Optimización y almacenamiento de assets visuales en `public/assets/img/`.
- **Favicon & Manifest Icons**: Suministro de iconos para PWA en múltiples tamaños (192x192, 512x512) cumpliendo el estándar `standalone`.

## Constraints
- **PROHIBIDO**: Uso de CDNs (Google Fonts, Font Awesome, Cloudflare).
- **PROHIBIDO**: Referenciar URLs externas en archivos CSS o HTML.
- **ESTRICTO**: Los iconos nuevos deben preferir la fuente Material Icons existente para mantener la consistencia visual.
- **ESTRICTO**: Todo asset nuevo debe guardarse físicamente en el proyecto y registrar su ruta relativa.

## Technical Context
- **Fuentes**: Ubicadas en `public/assets/fonts/`.
- **Estilos de Iconos**: Centralizados en `public/assets/css/material-icons.css`.
- **Implementación DOM**: `<span class="material-icons">nombre_del_icono</span>`.

## Error Handling Standards
- Si un icono no carga, verificar la ruta en el CSS relativo al archivo `.ttf`.
- Asegurar que el `Content-Type` devuelto por el servidor para archivos `.ttf` sea correcto para evitar avisos en consola.

## Onboarding Checklist
1. Validar la existencia de `MaterialIcons-Regular.ttf` antes de proponer cambios de UI.
2. Confirmar que `material-icons.css` está correctamente vinculado en el `<head>` de la página.
3. Al agregar imágenes, registrarlas siempre en la carpeta `img/` y no en la raíz.
