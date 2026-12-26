---
name: godot-physics
description: Resolver colisiones, plataformas, vehículos, gravedad, áreas y movimiento 2D o 3D en Godot.
---

# Godot · Movimiento y física

1. Elegí CharacterBody para control directo, RigidBody para respuesta por fuerzas, StaticBody para obstáculos y Area para sensores. Dibujá una matriz de capas y máscaras indicando quién detecta a quién.
2. En _physics_process integrá aceleración por delta. En CharacterBody de Godot 4 asigná velocity en unidades por segundo y llamá move_and_slide sin volver a multiplicar por delta. move_and_collide recibe desplazamiento.
3. Para objetos veloces evaluá barrido de forma o detección continua. Si un callback bloquea la modificación de una forma, diferí ese cambio. Evitá aplicar el mismo contacto desde ambos cuerpos.
4. Probá a varios FPS, con paredes finas, pendientes, esquinas, aparición solapada y dos contactos simultáneos. Registrá normal, velocidad y tick de la primera divergencia.
