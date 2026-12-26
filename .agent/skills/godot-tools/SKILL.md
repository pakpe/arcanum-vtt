---
name: godot-tools
description: Automatizar el editor Godot con @tool, EditorPlugin, importadores y herramientas de autoría.
---

# Godot · Herramientas del editor

1. Elegí script puntual para una transformación única o EditorPlugin para acciones recurrentes. Separá ejecución de editor y juego con Engine.is_editor_hint. Evitá modificar escenas al inspeccionar propiedades.
2. Para nodos que deban persistir asigná owner a la raíz editada tras añadirlos. Registrá operaciones y reversión con EditorUndoRedoManager. Comprobá que la selección pertenezca a la escena correcta.
3. Emparejá altas de paneles, señales y tipos personalizados con su limpieza en _exit_tree. En importadores declará dependencias y evitá escribir sobre fuentes.
4. Probá activar, desactivar, reactivar, deshacer, rehacer, guardar y reabrir. Confirmá que el juego exportado funcione sin servicios exclusivos del editor.
