---
name: godot-testing
description: Reproducir errores Godot, ejecutar pruebas de escenas, detectar regresiones y validar proyectos desde CLI.
---

# Godot · Pruebas y diagnóstico

1. Reducí el fallo a escena, semilla, estado e interacción. Separá importación, errores del parser, fallos de ejecución y defectos visuales. Capturá el primer error y su pila.
2. En Godot 4 importá primero con --headless --path RUTA --import. Para una prueba de arranque ejecutá godot --headless --path RUTA --script /ruta/scripts/smoke.gd desde esta skill. Instancia la escena inicial y observa varios frames. Usá un perfil de prueba si el juego guarda al iniciar.
3. Revisá código de salida y registros buscando SCRIPT ERROR y ERROR incluso si el proceso devuelve cero. Limitá el tiempo del proceso desde el ejecutor. Para probar reglas agregá aserciones sobre estado y devolvé quit(1) al fallar.
4. Repetí el caso original y un control negativo. Para gráficos esperá RenderingServer.frame_post_draw con pantalla real. Indicá qué quedó sin comprobar en hardware.
