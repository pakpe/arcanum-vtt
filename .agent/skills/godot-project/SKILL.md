---
name: godot-project
description: Crear proyectos Godot 4, localizar el ejecutable, configurar el motor o preparar un entorno de desarrollo.
---

# Godot · Proyectos y motor

1. Buscá project.godot, config/features, run/main_scene, renderer, archivos .csproj y addons. Confirmá el binario con --version. Si hay varias raíces usá la que contiene la escena del pedido. Evitá migraciones incidentales.
2. Para un proyecto vacío con GDScript usá scripts/start.gd mediante godot --headless --script /ruta/start.gd -- /ruta/nueva 2d o 3d. Elegí una ruta absoluta sin proyecto previo. Genera un objeto controlable con flechas y una escena con cámara en 3D.
3. Para C# comprobá edición .NET, SDK y compilación. Para GDExtension verificá bibliotecas por arquitectura. Mantené los metadatos UID y excluí cachés .godot del control de versiones.
4. Importá con godot --headless --path RUTA --import y ejecutá con --path RUTA. Confirmá escena visible, entrada y cierre. Ajustá acciones, escalado y backend al hardware objetivo.
