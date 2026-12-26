---
name: godot-ai
description: Crear comportamientos de enemigos, compañeros y NPC con navegación 2D o 3D, percepción y decisiones en Godot.
---

# Godot · IA y navegación

1. Separá percepción, memoria, decisión y locomoción. Guardá última posición conocida y tiempo de pérdida. Usá umbrales distintos para entrar y salir de un estado y evitá cambiar de objetivo cada cuadro.
2. Esperá sincronización del mapa de navegación antes de pedir rutas. Ajustá radio y horneado al cuerpo. Actualizá target_position cuando el destino cambie significativamente y consultá get_next_path_position durante los ticks activos de seguimiento.
3. Si usás avoidance aplicá la velocidad calculada una sola vez. Distinguí evasión local de ruta global. Detectá falta de avance y fijá una salida para destinos inaccesibles.
4. Probá puertas cerradas, objetivos eliminados, rutas parciales y grupos en pasillos. Escaloná consultas y medí el coste con la población prevista.
