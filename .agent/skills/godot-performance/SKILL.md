---
name: godot-performance
description: Diagnosticar caídas de FPS, latencia, tirones y consumo de memoria en Godot.
---

# Godot · Rendimiento

1. Fijá semilla, resolución, backend, versión, dispositivo y recorrido. Medí tras calentar cachés. Registrá tiempos de cuadro mediano y p95, física, scripts, draw calls y memoria. A 60 FPS el presupuesto es 16,67 ms.
2. Reducí resolución temporalmente para contrastar carga de píxeles. Aislá por separado simulación, renderizado y carga de recursos. No infieras rendimiento gráfico de una ejecución headless.
3. Según el cuello medido, evaluá índices espaciales, actualización escalonada, MultiMesh, reducción de transparencias o carga anticipada. Al reciclar nodos limpiá señales, temporizadores y estado mutable.
4. Repetí el recorrido con una sola variable modificada. Compará picos y memoria tras varios reinicios. Verificá que el mundo fuera de pantalla conserve su comportamiento esperado.
