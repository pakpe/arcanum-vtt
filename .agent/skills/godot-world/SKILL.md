---
name: godot-world
description: Crear mundos procedurales, mapas por sectores, mazmorras y niveles reproducibles en Godot.
---

# Godot · Generación y niveles

1. Definí restricciones de conectividad, acceso a objetivos y separación entre puntos. Derivá semillas estables por sector y propósito. Guardá versión del generador si una partida debe sobrevivir a cambios.
2. Generá datos antes de instanciar escenas. Verificá conectividad con recorrido sobre celdas o grafo, incluyendo llaves y dependencias. Limitá reintentos y prepará una disposición válida de reserva.
3. Para streaming usá márgenes de descarga mayores que los de carga. Prepará datos en segundo plano y aplicá cambios al árbol activo en el hilo principal. Descartá resultados obsoletos por identificador.
4. Repetí una semilla con distinto orden de carga, cruzá bordes negativos y verificá que los cambios del jugador persistan al regresar.
