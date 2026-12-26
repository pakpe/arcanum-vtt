---
name: godot-audio
description: Implementar sonido espacial, música adaptativa, ambientes y mezcla de buses en Godot.
---

# Godot · Audio interactivo

1. Separá música, ambiente, UI y efectos por buses cuando necesiten ajuste independiente. Elegí AudioStreamPlayer para UI y música y su variante 2D o 3D para fuentes del mundo. Comprobá qué oyente está activo.
2. Ubicá emisor y oyente en el mismo espacio evitando restar dos veces la cámara. Ajustá distancia y atenuación con recorridos a izquierda, derecha y lejos. Limitá voces repetidas y separá sonidos de una vez de bucles persistentes.
3. Para capas musicales sincronizadas mantené el transporte común y variá ganancia. Suavizá cambios de intensidad con histéresis. Convertí ganancia lineal a dB con un piso positivo.
4. Probá pausa, silencio, cambio de escena y fuentes eliminadas. Escuchá la mezcla real. El controlador de audio ficticio solo permite validar lógica.
