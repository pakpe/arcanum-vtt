---
name: godot-network
description: Crear cooperativo, partidas en red, replicación y sincronización de estado con Godot MultiplayerAPI.
---

# Godot · Multijugador

1. Definí autoridad por entidad y qué queda local. Separá comandos de jugador, estado replicado y efectos. Asigná autoridad de manera consistente en todos los pares y mantené rutas RPC equivalentes.
2. Usá MultiplayerSpawner para el ciclo de vida y MultiplayerSynchronizer para propiedades compatibles. Identificá recursos por ID estable. Validá remitente y reglas en la autoridad antes de confirmar cambios.
3. Diferenciá eventos fiables de instantáneas frecuentes. Incluí tick y descartá datos atrasados. Interpolá estados remotos y reconciliá predicción solo donde aporte respuesta.
4. Probá con dos procesos y perfiles separados, ingreso tardío, latencia, desconexión y reconexión. Verificá que una acción única no se replique dos veces en el anfitrión.
