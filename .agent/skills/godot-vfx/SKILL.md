---
name: godot-vfx
description: Diseñar shaders, partículas, luces, sombras, postprocesado y respuesta de cámara en Godot.
---

# Godot · Shaders y efectos

1. Definí qué evento debe leerse y cuánto dura. Separá el efecto visual de la regla que lo dispara. Elegí canvas_item para 2D o spatial para superficies 3D. Comprobá soporte del backend objetivo.
2. Usá uniformes por instancia o duplicá materiales al variar un objeto. Para lectura de pantalla verificá el orden de copia y BackBufferCopy si se superponen pases. Conservá el HUD legible.
3. Ajustá límites de visibilidad de partículas y espacio local o global según deban seguir al emisor. Reutilizá efectos frecuentes y limitá luces con sombras simultáneas.
4. Compará capturas con y sin efecto, medí tiempo de GPU en la peor escena y probá una opción de movimiento reducido para flashes y sacudidas intensas.
