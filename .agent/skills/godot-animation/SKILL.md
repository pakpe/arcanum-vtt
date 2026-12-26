---
name: godot-animation
description: Animar sprites, esqueletos, transiciones, cinemáticas y movimiento raíz en Godot.
---

# Godot · Animación de personajes

1. Elegí AnimatedSprite2D para secuencias de cuadros, AnimationPlayer para pistas coordinadas y AnimationTree para mezclas. Asegurá que un solo sistema gobierne la reproducción final.
2. Definí poses base y pistas RESET para propiedades que deban restablecerse. Alineá pivotes y fotogramas de contacto. En 3D verificá retargeting, orientación y escala de huesos.
3. Si extraés movimiento raíz aplicá el desplazamiento a través de la física una sola vez. Para acciones interrumpibles mantené el estado lógico independiente de animation_finished, especialmente con bucles.
4. Probá transiciones rápidas, pausa, cancelación, cambios de dirección y salto de cinemática. Verificá que se recuperen cámara, control y estado de colisión.
