---
name: godot-input
description: Implementar InputMap, mando, teclado, ratón, táctil, reasignación y controles accesibles en Godot.
---

# Godot · Controles y accesibilidad

1. Definí acciones por intención y conservá bindings existentes. Separá pulsaciones únicas en _unhandled_input de ejes continuos en física. El sondeo de Input sigue viendo acciones consumidas por la UI, así que bloqueá explícitamente el juego al abrir un modal.
2. Usá Input.get_vector para diagonales y zona muerta. Acumulá desplazamiento relativo del ratón sin multiplicarlo otra vez por delta. En táctil asociá dedos por índice y liberá estados al perder foco.
3. Al reasignar detectá duplicados dentro del mismo contexto, permití cancelar y restaurar. Actualizá las indicaciones al cambiar de dispositivo.
4. Probá desconectar el mando, alternar foco, cerrar un menú manteniendo una tecla y completar el flujo solo con teclado o mando.
