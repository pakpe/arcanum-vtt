---
name: godot-ui
description: Crear HUD, menús, diálogos, inventarios y traducciones con Control en Godot.
---

# Godot · Interfaz y localización

1. Diseñá la jerarquía de Control con anclas en la raíz y Containers para distribuir contenido. Un Container recalcula la posición de sus hijos. Animá un nodo interior para conservar la distribución.
2. Usá Theme para estados de foco, contraste y tamaños. Marcá decoración con mouse_filter IGNORE. En modales guardá el foco previo, asigná el inicial al mostrarlos y restauralo al cerrar.
3. Si el árbol se pausa, configurá el modo de proceso del menú y detené la entrada del mundo. Usá claves de traducción, parámetros y plurales, con fuentes que incluyan los glifos necesarios.
4. Probá texto largo, pantalla estrecha, escalado alto, navegación sin ratón y dos aperturas sucesivas. Confirmá que el clic de cierre no alcance el mundo.
