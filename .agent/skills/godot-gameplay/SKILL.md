---
name: godot-gameplay
description: Implementar mecánicas, turnos, inventarios, habilidades, economía, puntuación y balance en Godot.
---

# Godot · Reglas y progresión

1. Modelá acciones como entrada, precondiciones, transición y resultado. Definí quién puede confirmar una acción y cómo se deshace o reinicia. Usá eventos para reflejar el resultado en UI y audio.
2. Representá objetos por identificadores estables y definiciones separadas de cantidades. Aplicá coste y recompensa en una sola operación. Evitá duplicación al reintentar una señal o cerrar una animación.
3. Para turnos separá planificación y resolución. Para tiempo real definí si un temporizador usa tiempo de juego o real y qué sucede en pausa. Aislá el generador aleatorio de reglas del usado en efectos.
4. Probá valores límite, entrada repetida, empate, recursos insuficientes y reinicio. Para balance compará varias semillas y reportá duración, dispersión y estrategias dominantes.
