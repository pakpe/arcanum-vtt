---
name: godot-3d
description: Crear niveles, iluminación, materiales y cámaras 3D en Godot para primera persona, tercera persona o vista aérea.
---

# Godot · Escenarios 3D

1. Construí un bloque de referencia con escala consistente, eje Y vertical y avance local hacia -Z. Verificá tamaño de puertas, pendientes y distancia de cámara con una figura de referencia.
2. Separá pivotes de giro horizontal y vertical. Para tercera persona probá SpringArm3D con exclusión del jugador. Para selección proyectá un rayo desde Camera3D con coordenadas de su viewport.
3. Ajustá planos near y far al rango útil. Comprobá normales, UV, exposición y lectura de siluetas antes de agregar efectos. Usá colisión simple para móviles y geometría cóncava solo donde corresponda a superficies estáticas.
4. Recorré el nivel con contraluz, pasillos estrechos y cámara contra una pared. Verificá escala y materiales en el renderizador de destino.
