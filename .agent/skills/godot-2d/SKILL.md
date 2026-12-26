---
name: godot-2d
description: Construir niveles 2D en Godot con sprites, TileMapLayer, plataformas, vista cenital o isométrica y cámaras.
---

# Godot · Mundos 2D

1. Elegí escala de arte y tamaño lógico con una captura de referencia. Separá suelo, obstáculos, actores y primer plano. Para ordenar por altura situá el origen en los pies y comprobá y_sort_enabled y z_index.
2. En versiones con TileMapLayer convertí coordenadas globales con to_local y local_to_map. Volvé con map_to_local y to_global. Conservá TileMap en proyectos antiguos si migrar excede el pedido.
3. Definí límites de Camera2D con el tamaño real del nivel. Si hay zoom o desplazamiento convertí el puntero por el canvas del mundo. Separá HUD en CanvasLayer.
4. Probá esquinas, cambio de capa, objetos parcialmente ocultos y dos relaciones de aspecto. Para pixel art revisá filtrado nearest y desplazamientos subpíxel con cámara móvil.
