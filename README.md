# Arcanum para Godot

### Buscador y atajos

Abrí el buscador con **Ctrl+K**, con la lupa inferior o desde **Partida → Buscar recursos y acciones**. Encontrá acciones por nombre y mapas, personajes, ilustraciones y audio de la historia seleccionada por nombre, archivo o etiquetas; la búsqueda ignora mayúsculas y tildes. Los recursos archivados no aparecen. Al abrir un resultado de recurso se selecciona en Biblioteca sin reproducirlo ni publicarlo.

En **Partida → Configurar atajos** podés reasignar búsqueda, guardado, encuadre, pantalla completa, Biblioteca, diario, copiar, pegar, duplicar, deshacer y rehacer. Elegí una acción y pulsá **Ctrl+letra** o una tecla **F1–F12**; la tecla F sin modificadores se admite para encuadrar. Arcanum rechaza combinaciones duplicadas, Ctrl+A, Ctrl+X y Ctrl+Mayús+Z; esta última permanece disponible para rehacer. Esc cancela la captura y **Restablecer valores iniciales** recupera los predeterminados. Los atajos se guardan en este equipo, fuera de la partida y del ZIP.

Las combinaciones mencionadas en el resto de esta guía son los valores iniciales. Los atajos de edición actúan en el panel correspondiente y no sustituyen la edición normal dentro de los campos de texto. Para proteger una operación en curso, terminá el arrastre o dibujo antes de usar un atajo global.

### Historial de versiones

En **Partida**, seleccioná una partida guardada y buscá **Historial de la partida seleccionada**. Cada guardado manual posterior al primero conserva la versión anterior, hasta un máximo de 20 versiones por partida. Las versiones más antiguas se retiran al superar ese límite. Las partidas existentes empiezan a generar historial a partir de su próximo guardado.

Elegí una fecha y pulsá **Abrir versión anterior**. Tras confirmar, se abre como una partida nueva sin reemplazar la versión actual; guardala con Ctrl+S y un nombre para conservarla. Una versión dañada o con recursos faltantes aparece como no disponible. Al mover una partida a la papelera, su historial la acompaña; al restaurarla vuelve con ella. La eliminación definitiva también elimina su historial.

El historial se guarda solo en este equipo y no se incluye en el ZIP. Para trasladar una versión anterior, abrila y guardala como partida nueva antes de exportar con **Incluir partidas en ZIP**. El autoguardado mantiene su recuperación independiente y no añade versiones a este historial.

### Diario de campaña

Abrí **Diario de campaña** en la barra lateral. El diario es privado del máster y pertenece a la partida completa, no a un mapa. Elegí día, mes y año y pulsá **Fijar fecha**, o usá **Avanzar un día**. El calendario sigue las reglas gregorianas, incluidos los años bisiestos; admite años del 1 al 9999.

Pulsá **+ Nueva sesión**, escribí un título y un resumen y elegí **Guardar sesión**. Se registra con la fecha actual de campaña y aparece en orden cronológico; el panel muestra la última sesión. Para corregirla, seleccionala, editá su contenido y guardala. **Eliminar** pide confirmación. Cada partida admite hasta 500 sesiones, con resúmenes de hasta 12 000 caracteres.

Los cambios se conservan al guardar la partida o mediante el autoguardado configurado. Para trasladar el diario, marcá **Incluir partidas en ZIP** al exportar la historia. Los diarios contienen notas privadas del máster: compartí ese ZIP solo con quienes deban verlas. Las partidas anteriores se abren con el diario vacío.

En **Misiones**, dentro del diario, creá misiones principales o secundarias con una descripción privada y estado activo, completado o fallido. Guardá primero la misión y añadí sus objetivos; cada objetivo tiene su propio estado. Seleccioná una misión u objetivo para editarlos, y usá los botones de eliminación para retirarlos con confirmación. Guardá las ediciones de cada formulario antes de cambiar de selección y guardá la partida para conservarlas. El diario admite hasta 200 misiones y 50 objetivos por misión; viajan con las partidas incluidas en el ZIP.

En **Personajes y facciones** registrá PNJ, personajes y facciones. Cada registro tiene nombre, información pública y notas privadas. Guardá al menos dos registros para añadir una relación desde uno hacia otro: escribí su descripción pública o privada y guardala. Las relaciones entrantes permiten volver al registro de origen. Cambiar un nombre conserva sus relaciones; eliminar un registro, previa confirmación, elimina también las relaciones vinculadas.

Todo permanece privado hasta elegir **Mostrar información pública en visor**. Para incluir un nombre, autorizá y guardá su registro; para incluir una relación, autorizala y guardala también, y autorizá el registro de destino. Solo se publican el nombre, el texto público y las relaciones autorizadas que caben en la publicación; las notas privadas nunca se incluyen. Se muestra una copia: las ediciones posteriores no cambian lo que ya se ve hasta volver a publicar o pulsar **Retirar publicación**. El registro admite 200 entradas y 500 relaciones. Guardá la partida y marcá **Incluir partidas en ZIP** para trasladarlo; ese ZIP también contiene las notas privadas.

Abrí **Biblioteca** junto al zoom para importar mapas, retratos, ilustraciones y audio. **Abrir carpeta** muestra las copias guardadas por categoría. **Archivar** permite quitar un recurso del listado y recuperarlo desde **Archivados**. Si falta un archivo, elegí la historia y usá **Volver a vincular**.

[Estado del proyecto, guía de la biblioteca y roadmap](ROADMAP.md)

### Buscar y etiquetar recursos

En **Biblioteca**, elegí una historia y el tipo de recurso. Podés combinar el nombre visible o de archivo, el formato y las etiquetas. Para personajes también podés elegir **PJ** o **NPC**. **Limpiar** quita los filtros de búsqueda dentro de la categoría actual.

Seleccioná un recurso y pulsá **Etiquetas…**. Escribí hasta 20 etiquetas de 40 caracteres cada una, separadas por comas. Guardá el campo vacío para quitarlas. La búsqueda acepta coincidencias parciales e ignora mayúsculas y tildes. Por ejemplo, con `bosque, capitulo 2` aparecen los recursos que cumplen ambas condiciones. Podés filtrar también en **Archivados**.

Las etiquetas se guardan en `etiquetas.json` por historia y viajan en el ZIP. Las miniaturas de mapas, ilustraciones y retratos se generan al abrir la historia por primera vez. Arcanum las guarda en `.miniaturas`, las reutiliza al iniciar y las recalcula si cambia la imagen o el encuadre. La caché queda fuera del ZIP.

### Recuperar recursos y conservar partidas

En la primera apertura, Arcanum crea `recursos.json` en cada historia con recursos. Los guardados anteriores se siguen leyendo por nombre de archivo. El próximo guardado usa identificadores permanentes para mapas y fichas. Conservá el índice junto con las carpetas de la historia y los JSON de las fichas. **Exportar ZIP** incluye el índice. Para abrir los ZIP nuevos con partidas usá esta versión o una posterior.

1. Si una partida indica **Falta** y el nombre de un archivo, pulsá **Retomar**. También podés entrar por **Biblioteca**, elegir la historia y seleccionar el faltante.
2. Pulsá **Volver a vincular** y elegí el archivo original o una copia con la misma extensión. Puede tener otro nombre. Arcanum valida el formato y copia el archivo a la ubicación esperada. El archivo elegido permanece donde estaba.
3. Repetí el proceso para los demás faltantes y pulsá **Retomar**. Si también se perdió la hoja JSON de un personaje o el índice de la historia, recuperalos desde un respaldo.

### Historias y plantillas

Abrí **Biblioteca** y elegí una historia o escribí un nombre y pulsá **Crear**. Cada historia tiene Mapas, Personajes, Ilustraciones y Audio en su propia carpeta. La primera apertura prepara **La voz de Aureon** con el contenido de fábrica y copia las importaciones de la estructura anterior sin borrar los originales. Los recursos se leen del disco. Conservá juntos los archivos de imagen y sus JSON.

### Personajes de la historia

En **Biblioteca → Personajes** podés preparar el reparto sin colocar fichas en el mapa.

- **Crear personaje** abre una hoja nueva. Elegí PJ o NPC, completá la hoja y pulsá **Guardar personaje**. Podés elegir un retrato o conservar el icono predeterminado.
- Para cambiar una imagen existente, seleccioná **Editar → Retrato → Cambiar imagen**. Arrastrá la imagen dentro del círculo y ajustá el zoom con la rueda o el deslizador de 100 % a 800 %. **Centrar** conserva el zoom y **Restablecer** recupera el encuadre inicial. **Guardar personaje** actualiza todas las fichas vinculadas de la historia. La imagen completa y el encuadre se guardan por separado y viajan en el ZIP. Al reemplazar la imagen se conserva la anterior en un archivo local .bak. **Cancelar** descarta los cambios.
- **Editar** permite cambiar el nombre, tipo, características, habilidades, equipo, inventario y hechizos. El selector PJ/NPC está arriba en la hoja. Al guardar se abre la pestaña del tipo elegido. Las fichas que ya estaban en la mesa conservan su hoja y su tipo.
- **Duplicar** abre una copia independiente que podés renombrar y guardar con otro retrato. **Cancelar** descarta el borrador.
- **Quitar** oculta al personaje de la lista y conserva sus archivos para las partidas. Para recuperarlo marcá **Archivados**, seleccionalo y pulsá **Restaurar**.

Para guardar una plantilla desde el tablero, elegí la historia de destino y abrí la ficha con doble clic. **Guardar plantilla** aplica las ediciones y crea una copia con retrato, hoja, objetos, oro, equipo, ataques, hechizos, defensas y espacios máximos. Las copias empiezan con PG y espacios completos. La posición, los turnos, las condiciones y la concentración pertenecen al encuentro. Cada nueva plantilla recibe un archivo propio. Para diferenciar variantes, cambiales el nombre en la hoja.

**Exportar ZIP** empaqueta los recursos de la historia seleccionada, incluidas las plantillas y marcas de archivo. Para trasladar el progreso, guardá antes con Ctrl+S y marcá **Incluir partidas en ZIP** en Biblioteca. Se incluyen todas las partidas guardadas de esa historia. Las partidas incluyen las crónicas, referencias privadas y pistas de sus escenas. Quedan fuera la papelera, los respaldos, los cambios sin guardar y los perfiles de cámara. Límite de 2000 archivos y 512 MiB descomprimidos por ZIP.

### Valores provisionales de las fichas originales

En **Características**, el aviso **Por revisar** identifica los atributos importados fuera del intervalo de 1 a 30 que todavía usan el valor provisional 10. En **Habilidades** se conserva la nota original. Cambiar la puntuación oculta el aviso de ese atributo y conserva la nota. Las diferencias de PG máximos también están detalladas en la [comparación de las cuatro fichas](ROADMAP.md#comparación-de-las-fichas-originales).

### Revisar una historia antes de importarla

1. Elegí **Biblioteca → Importar ZIP**. La vista previa muestra el nombre original, las cantidades por categoría, los archivos de recursos y las partidas. Todavía no se extrae nada.
2. Revisá **Nombre de destino**. Si la historia ya existe, Arcanum propone una copia numerada. Podés escribir otro nombre libre, recuperar la propuesta con **Usar sugerido** o pulsar **Cancelar**. Cada importación crea una historia independiente y conserva la original.
3. Pulsá **Importar historia**. Las partidas quedan vinculadas a los mapas y personajes de la copia. Si cambió el ZIP o se ocupó el destino, volvé a abrir el archivo y revisá la propuesta.

Los ZIP anteriores sin índice siguen siendo compatibles. Si el ZIP contiene dos rutas iguales, incluso si solo cambian las mayúsculas, corregí el duplicado en origen y volvé a exportar.

### Mezcla de audio por escena

Abrí **Mezcla de audio** en la barra izquierda. Pulsá el botón de una pista para reproducirla y volvé a pulsarlo para reiniciarla. Podés combinar una pista de cada canal.

| Canal | Pistas incluidas |
| --- | --- |
| Música | Senderos de Aureon, Taberna, Batalla y Cripta |
| Ambiente | Lluvia suave, Bosque nocturno, Chimenea, Puerto y Caverna |
| Efectos | Campana, Trueno, Espada, Flecha, Puerta y Hechizo |

En **Biblioteca de audio** podés importar MP3, WAV u Ogg. Seleccioná un archivo y pulsá **Música**, **Ambiente** o **Efectos** para asignarle un único canal. Si no tiene categoría, Arcanum usa el canal guardado en la partida o intenta reconocerlo por el nombre. Si no lo reconoce, lo muestra en Efectos.

- Ajustá el volumen y el silencio de cada canal. En **Opciones** podés configurar el bucle y el fundido entre pistas (de 0 a 10 segundos). Música y ambiente empiezan con el bucle activado. El canal de efectos también controla los sonidos de magia, que conservan su volumen propio.
- Activá **Al entrar** en cada canal que quieras iniciar al abrir el mapa o cargar la partida. Por defecto está desactivado. Usá **Ctrl+S** para guardar la selección y los ajustes por mapa. La posición de reproducción no se guarda.
- Pausar la proyección solo oculta la imagen. **Detener todo** corta de inmediato las pistas, la vista previa y los sonidos de magia. Conserva los ajustes para la próxima entrada.

### Automatización de escenarios

Abrí **Eventos** en la barra lateral. Cada evento pertenece al mapa actual. Escribí un nombre, elegí cuándo se activa y qué hace, y pulsá **Guardar evento**. Podés editarlo, pausarlo o ejecutarlo desde su botón. Los eventos únicos recuerdan si ya se ejecutaron. Activá **Repetir** para permitir nuevas ejecuciones.

- Los desencadenantes incluyen la entrada a un mapa o una zona, la apertura de una puerta o un cofre, una ronda y la derrota de una ficha. Para una zona pulsá **Definir zona en el mapa** y marcá dos esquinas.
- Las acciones permiten cambiar las luces, reproducir un efecto de la biblioteca, revelar la zona marcada, mostrar una ilustración, aplicar daño de trampa, adelantar los refuerzos de un encuentro o desbloquear una puerta o una salida.
- Las trampas de zona afectan a la ficha que entra. Para trampas de puertas, cofres y eventos manuales, seleccioná primero la ficha que recibe el daño. La entrada en zona vuelve a detectarse cuando la ficha sale y entra de nuevo.
- En **Grupo y viajes** podés bloquear una conexión. Un evento puede desbloquearla desde cualquiera de sus extremos. El traslado directo sigue disponible para el máster.
- Guardá la partida para conservar eventos, pausas y ejecuciones. Editar un evento reinicia su estado de ejecución. Al cargar una partida se conserva el estado y no se ejecutan los eventos de entrada al mapa por la carga.

### Encuentros y refuerzos

Abrí la bandera de **Encuentros** o entrá desde **Combate → Encuentros y refuerzos**. Cada mapa admite un encuentro activo. La preparación es privada.

1. Escribí un nombre, elegí un PNJ de la historia y asignale una ronda. Activá **Oculto** si querés revelarlo más adelante.
2. Pulsá **Colocar PNJ en el mapa** y hacé clic en cada posición. Podés cambiar de PNJ y ronda entre clics. Para recolocar uno, pulsá su nombre, ajustá la ronda y marcá el nuevo punto. El botón **Visible** u **Oculto** cambia su visibilidad inicial.
3. En **Recompensas**, elegí el oro, los objetos y sus cantidades. **Guardar plantilla** la añade a la biblioteca de esta historia y a su próxima exportación ZIP. Podés utilizarla en otros mapas de la misma historia. Las posiciones son relativas al mapa.
4. Pulsá **Desplegar encuentro**. La ronda 1 aparece de inmediato. Las siguientes entran al avanzar la iniciativa en **Combate**. Si ya estás en combate, la ronda actual cuenta como la primera del encuentro. Podés adelantar la siguiente oleada. Un PNJ oculto queda fuera del visor y de la iniciativa hasta pulsar **Revelar**. La niebla y la iluminación siguen vigentes.
5. **Entregar a la reserva** añade las recompensas a **Botín** una sola vez. **Reiniciar encuentro** repone los PNJ del encuentro en el mapa y reinicia sus oleadas. Conserva los PJ, los demás personajes, la partida y la entrega de recompensas. **Cerrar encuentro** retira los enemigos y descarta el botín pendiente. Las copias y las fichas trasladadas a otro mapa dejan de pertenecer al encuentro.

La dificultad es orientativa. Compara los PG totales de los enemigos de todas las rondas con los PG actuales de los PJ del mapa. Por debajo del 60 % se indica baja, desde el 60 % media, desde el 110 % alta y desde el 160 % muy alta. No pondera defensas, habilidades ni la separación entre oleadas.

Guardá con **Ctrl+S** para conservar el encuentro en curso, incluidos los refuerzos que ya llegaron y las recompensas entregadas. Guardar la plantilla y guardar la partida son acciones independientes.

### Grupo y viajes

Abrí el icono de mapa con flecha de la barra izquierda. Arrastrá un marco sobre las fichas o usá **Ctrl + clic** para sumar o quitar una. Los botones permiten elegir todos los PJ, los PNJ o todas las fichas.

- Arrastrá una ficha seleccionada para desplazar el grupo. **Mayús** permite mover fichas inmovilizadas. **Ctrl+Z** y **Ctrl+Y** deshacen y rehacen hasta 30 desplazamientos mientras sigas en el panel y en el mismo mapa.
- **Ctrl+C** copia la selección. Pulsá **Ctrl+V** y hacé clic en el mapa para pegarla. **Ctrl+D** duplica junto al grupo. Las copias no heredan el control remoto.
- Elegí un mapa de la misma historia y pulsá **Trasladar selección**. La llegada se centra en la última posición de salida del grupo en ese mapa o, en la primera visita, en el centro. Los personajes salen de la iniciativa de origen y conservan sus hojas, recursos y permisos. Los vínculos entre fichas se mantienen cuando viajan juntas.
- Para preparar una ruta elegí **Puerta**, **Escalera** o **Portal**, pulsá **Colocar conexión** y hacé clic en el mapa. Esto crea un enlace de ida y vuelta sin trasladar fichas. En cada extremo, **Mover** permite ajustar el punto con un clic. **Quitar** elimina la conexión de ambos mapas tras confirmar.
- Para usar una conexión, seleccioná las fichas y pulsá el botón numerado con el destino. Las marcas de viaje solo aparecen en la mesa del máster. Guardá la partida con **Ctrl+S** para conservar los cambios.

### Accesos rápidos de la mesa

- En **Mediciones** y **Niebla de guerra**, pulsá la herramienta o la forma que querés usar. La selección queda resaltada.
- En **Combate**, elegí el arma y el modo de tirada. **Daño** abre los tipos disponibles. Solo **Atacar** resuelve el ataque.
- En **Magia**, pulsá el nombre del conjuro para ver el repertorio. Usá la estrella para agregarlo a favoritos o quitarlo. Los favoritos se guardan en este equipo y aparecen como botones cuando el lanzador puede usarlos. Podés ajustar la forma, el daño y la regla antes de lanzar.
- En **Estados**, pulsá cada condición para activarla o retirarla. Podés mantener varias activas a la vez.
- En **Inventario** y **Botín**, filtrá el catálogo por armas, armaduras, escudos, objetos o magia. **Todo** recupera la lista completa.

### Crónicas, pistas e ilustraciones por escena

Cada mapa de la partida tiene su propia crónica y hasta 80 pistas. Abrí **Crónicas** con el botón del libro de la izquierda. El nombre del mapa aparece arriba del panel.

Las pistas y las ilustraciones se eligen con botones. Si hay más de seis pistas, pulsá el título de la actual para desplegar las demás. Las colecciones grandes de ilustraciones conservan su listado. Elegir una pista o una imagen mantiene la selección en privado hasta pulsar **Mostrar en visor**.

1. Escribí en **Solo máster** o usá **Añadir texto…** para incorporar La Voz de Aureon, la guía de PNJ, las mecánicas de Ostenwold o un archivo MD/TXT en UTF-8. El texto se añade al final de la crónica privada. El límite es de 100 000 caracteres por escena.
2. Pulsá **+ Nueva**. La referencia sirve para localizar la pista y queda oculta en el visor. En **Para mostrar a los jugadores** escribí hasta 480 caracteres, elegí una ilustración de la historia o combiná ambos. Para agregar imágenes usá **Biblioteca → Ilustraciones**.
3. Pulsá **Mostrar en visor** para publicar el mensaje y la imagen seleccionados. Podés editar la crónica o preparar otra pista sin cambiar la publicación visible. Para actualizarla, volvé a pulsar **Mostrar en visor**.
4. Usá **Volver al mapa** para retirar la publicación. La pausa deja el visor en negro. Cerrar el panel de Crónicas conserva lo publicado. Cambiar de mapa, cargar una partida o cerrar el visor retira la publicación.

Guardá con **Ctrl+S**. La crónica y las pistas se conservan en la partida. Al retomar, el visor empieza en el mapa. Los ZIP con partidas incluyen los secretos del máster y están destinados a trasladar la campaña completa.

### Perfiles de cámara

En **Jugadores → Perfil de cámara**, activá **Cambiar perfil al tirar iniciativa** y elegí un perfil en el selector inferior. Por defecto se usa **Combate**. Se guardan ambas preferencias. Los cambios durante una pelea se aplican al próximo inicio de combate. Si hubo cambio automático, al finalizar vuelve el perfil anterior. Si lo desactivás antes de tirar iniciativa, mantenés el control manual durante todo el encuentro.

En **Jugadores → Perfil de cámara**, elegí Personal, Exploración, Combate o Cinemática. **Personal** recupera los ajustes de la versión anterior. Escribí un nombre y pulsá **Guardar copia** antes de ajustar una variante. Los cambios se guardan automáticamente en el perfil activo. Para cambiarle el nombre, escribí el nuevo y pulsá **Renombrar**. **Eliminar** pide confirmación.

Arcanum recuerda el último perfil y sus ajustes entre partidas. Cada perfil guarda el zoom normal y máximo, las velocidades de seguimiento, entrada y regreso, la duración del encuadre y los interruptores de seguimiento y encuadre automático. El monitor, la pausa y la posición del mapa quedan fuera del perfil. Al cambiar de mapa se conserva el zoom del perfil.

En **Jugadores → Cámara de jugadores**, **Zoom máx.** limita el acercamiento automático entre 100 % y 800 %. El visor puede usar menos zoom para incluir a todos los objetivos visibles. **Acercamiento** controla la velocidad de entrada entre 0,25× y 3×. Los valores iniciales son 500 % y 1× (0,25 segundos). Estos dos ajustes, la duración, la velocidad de regreso y la de seguimiento se guardan automáticamente en `user://camara_visor.json` para todas las partidas de este usuario.

En **Jugadores → Cámara de jugadores**, **Mantener** fija cuánto tiempo queda encuadrada la acción, de 0 a 10 segundos. **Regreso** ajusta la velocidad de vuelta de 0,25× a 3×. Por defecto se mantiene 1,4 segundos y vuelve en medio segundo. **Seguimiento** controla el movimiento entre turnos. Con **Reducir animaciones** la vuelta es instantánea.

En **Jugadores**, **Encuadrar ataques y hechizos** está activo de entrada. Después de una acción válida, el visor reúne al atacante y sus objetivos visibles durante el tiempo elegido. Recupera el zoom anterior y vuelve a la ficha activa si está habilitado **Seguir turno en el visor**. Con el seguimiento apagado vuelve al encuadre manual. La niebla y la invisibilidad se respetan. Cambiar el zoom, tomar el control manual o pasar de turno interrumpe la transición.

En **Jugadores → Cámara de jugadores**, ajustá **Seguimiento** de 0,25× a 3× para suavizar o acelerar el seguimiento del turno y los movimientos de las fichas. El valor inicial es 1×. Podés cambiarlo durante el desplazamiento sin alterar el zoom. **Partida → Reducir animaciones** hace que la cámara llegue al destino al instante.

En **Jugadores** o **Combate**, activá **Seguir turno en el visor** para centrar la proyección en la ficha activa mientras se mueve. Las fichas invisibles u ocultas por la niebla conservan el encuadre anterior. Podés ajustar el zoom con la rueda sobre la miniatura o con el deslizador. Desactivar el seguimiento conserva tanto el zoom como la posición. Arrastrar o hacer clic en la miniatura, copiar la vista o encuadrar el mapa devuelve el control manual. A 100 % ya se ve todo el mapa, acercá la cámara para apreciar el desplazamiento.

**D20** junto a Biblioteca lanza un dado de veinte caras. Abrí **Dados ▾** para combinar hasta 20 dados D4, D6, D8, D10, D12, D20 y D% con los botones **+** y **−**. **Limpiar** reinicia la selección y el modificador. Para tirar 2D6 + 3, limpiá, pulsá dos veces **+** en D6, poné 3 en el modificador y pulsá **Tirar**.

El dado porcentual D% marca decenas de 00 a 90. **D100** prepara un D% y un D10 de unidades. Al elegir solo ese par, 00 y 0 equivalen a 100. En otras combinaciones D10 va de 1 a 10 y D% suma sus decenas.

La mesa y el visor en vivo muestran el resultado durante 5 segundos para un dado y 7 segundos para varios. Ajustá el sonido de la tirada en **Mezcla → Efectos**. Con animación reducida se omite el sonido de rodadura. La barra inferior detalla los resultados. Pasá el puntero por los botones para consultar la última tirada. Las tiradas libres no modifican el combate. **Partida → Reducir animaciones** muestra el resultado al instante.

**F11** alterna la pantalla completa de la mesa. Usá **»** junto al zoom para ocultar el panel derecho y **«** para recuperarlo. El panel se desliza y conserva su ancho. Para abrirlo y cerrarlo al instante activá **Partida → Reducir animaciones**. Arrastrá el separador dorado para ensanchar el panel o hacé doble clic para recuperar el ancho inicial.

En **Personajes** y en la **Biblioteca**, las pestañas **PJ** y **NPC** separan los personajes jugables de los no jugables. **Todos** reúne ambos grupos. La búsqueda de la mesa se aplica dentro de la pestaña elegida.

En **Jugadores**, elegí el segundo monitor y pulsá **Pantalla completa en monitor**. Con el visor activo, **Esc** vuelve al modo ventana y otra pulsación lo cierra. Podés arrastrar el visor desde el mapa o recuperarlo con **Centrar visor en esta pantalla**.

### Permisos y propiedad de fichas

Abrí **Partida → Permisos y fichas**. Desde este panel podés preparar la partida y probar los permisos antes de abrir la conexión.

1. Escribí un nombre y añadí un **Jugador** o un **Observador**. Cada partida admite hasta 32 participantes. El máster conserva el control local de todas las fichas.
2. Seleccioná un jugador y una ficha del mapa. Activá **Permitir movimiento** si corresponde y pulsá **Asignar**. Un jugador puede tener varias fichas. Cada ficha admite un solo titular. Asignarla de nuevo reemplaza al anterior.
3. Consultá **Permisos efectivos**. Las flechas mueven la ficha real una casilla como el jugador seleccionado. El movimiento requiere una ficha visible y capaz de moverse, un recorrido revelado y libre de muros y puertas cerradas y, en combate, el turno de la ficha.
4. Para retirar el control de una ficha elegí **Solo máster**. Pasar a observador o retirar al participante revoca sus asignaciones en todas las escenas. Volver a jugador requiere asignarlas de nuevo.
5. Cerrá el panel y guardá con **Ctrl+S**. El ZIP incluye participantes y permisos cuando exportás las partidas. Las fichas nuevas y duplicadas quedan bajo control del máster, igual que las partidas anteriores sin asignaciones.

La prueba local muestra al observador solo las posiciones de fichas visibles. El jugador puede consultar además el nombre y los PG de sus fichas visibles. Las notas, inventarios, registros y fichas ocultas quedan fuera de esas vistas. La pausa y las publicaciones bloquean el movimiento. El ZIP de la historia contiene información privada del máster y debe reservarse para el respaldo o traslado.

### Juego en red local

Pulsá **Red y chat** en la barra inferior para abrir **Partida** y ver **Permisos y fichas** y **Juego en red**. El botón **Chat** aparece al alojar una mesa o conectarte a una.

Usá la misma versión de Arcanum en los equipos de una red local de confianza. Solo el máster necesita la campaña. El anfitrión inicia la escucha de forma explícita en la dirección IPv4 elegida y el puerto TCP 28461.

1. **Máster.** Abrí la partida y configurá los participantes y sus fichas en **Partida → Permisos y fichas**. En **Partida → Juego en red**, elegí la IP de la red que compartís con los invitados y pulsá **Iniciar mesa**. La dirección `127.0.0.1` solo conecta procesos del mismo equipo.
2. **Invitaciones.** Seleccioná cada participante y pulsá **Copiar nueva invitación**. Pasá el código completo por un canal privado a esa persona. Quien tenga el código podrá ocupar su lugar. El código incluye la dirección, el certificado de la mesa y una clave aleatoria. La aplicación valida el certificado al conectar por WebSocket sobre TLS.
3. **Jugador u observador.** En tu equipo abrí **Partida → Juego en red**, pegá la invitación que empieza por `ARC1-` y pulsá **Conectar**. El observador recibe la imagen pública. El jugador también puede elegir entre sus fichas visibles, consultar sus PG y moverlas con las flechas cuando esté autorizado. El máster valida cada paso.
4. **Durante la sesión.** Volvé al tablero del máster para dirigir. El visor remoto sigue la cámara pública sin requerir un segundo monitor. Envía imágenes de 960 × 540 hasta cinco veces por segundo. Los invitados reciben el sonido de la escena en directo. Pausar retira la imagen y los controles de movimiento. Mostrar una pista o ilustración sustituye el tablero.
5. **Reconexión y cierre.** Si se corta la conexión, pegá otra vez la invitación vigente. Hay una sola conexión por participante. Desde **Partida → En línea** podés revocar el acceso o generar otro código. Renovarlo, cambiar de rol o retirar al participante invalida el anterior. **Cerrar mesa**, cargar otra partida o salir de la aplicación invalida todas las invitaciones. Los códigos no se guardan en partidas ni ZIP.

**Audio de la mesa.** El máster controla Música, Ambiente y Efectos desde **Mezcla de audio**. Se transmiten en estéreo las pistas incluidas y las importadas, con sus niveles, silencios, bucles y fundidos. Los invitados se incorporan al punto de reproducción actual sin instalar los archivos. La preescucha de Biblioteca queda en el equipo del máster. El sonido de un conjuro se comparte si el tablero está a la vista y tanto el lanzador como los objetivos están visibles al lanzarlo.

Cada jugador u observador puede ajustar el volumen de escucha (80 % inicial) y **Silenciar** en la parte superior del visor. Esto solo afecta a su equipo. La música y el ambiente siguen durante una publicación o pausa visual. Para cortar el audio de toda la mesa, el máster puede usar **Detener todo**. Al desconectarse, el visitante recupera los ajustes de su propia mesa local.

La transmisión usa el mismo canal cifrado del tablero. A 48 kHz, el audio estéreo de 16 bits requiere alrededor de 1,54 Mbit/s por invitado mientras suena, además de la imagen. Un pequeño búfer compensa variaciones de la red. Puede haber una demora breve o cortes si la conexión se satura.

Si falla la conexión, revisá que la mesa siga abierta, que la IP corresponda a la misma red y que el firewall permita Arcanum en la red privada. Esta versión está prevista para la LAN. No requiere exponer el puerto a Internet.

### Chat de la mesa

Cuando la mesa está en línea, el máster abre **Chat** desde la barra inferior del tablero. Los invitados lo encuentran arriba, junto al volumen. El número del botón indica los mensajes recibidos con el panel cerrado.

- **Toda la mesa** envía el mensaje a todos los participantes conectados, incluidos los observadores.
- **Privado** permite conversar entre el máster y un participante. El máster elige el nombre del destinatario. Los invitados eligen **Privado · Máster**. Si el destinatario se desconecta, el borrador del máster queda bloqueado hasta elegir otro destino.
- **Permitir escribir en el chat** aparece al seleccionar un destinatario en la mesa del máster. Los jugadores comienzan con escritura y los observadores con lectura. El cambio se aplica a los mensajes generales y privados. El permiso de movimiento se controla por separado.
- Escribí hasta 400 caracteres y pulsá **Enter** o **Enviar**. Cada invitado puede enviar un mensaje cada medio segundo.

Cada equipo conserva en memoria hasta 100 mensajes de su conexión. Al desconectarte se borra tu historial local. Los demás conservan los mensajes que ya recibieron. El chat queda fuera de las partidas, los ZIP y la imagen proyectada. Al reconectarte con la misma invitación conservás el permiso de escritura. Una invitación nueva restablece el permiso predeterminado del rol.

### Botín y cofres

Abrí **Partida → Botín y cofres**. Si hay una ficha seleccionada, su inventario aparece como origen. Para colocar un cofre, escribí su nombre, pulsá **Colocar cofre** y hacé clic en el mapa. Un clic sobre el cofre abre su inventario.

Elegí origen, destino, objeto y cantidad para transferir. Las fichas derrotadas siguen disponibles como origen. Para monedas, indicá la cantidad y pulsá **Transferir monedas**. La reserva del máster permite crear objetos de texto y añadir oro para preparar recompensas. Los objetos del catálogo conservan sus identificadores al transferirse.

Cada transferencia queda en el registro privado del encuentro con origen, destino y cantidad. **Deshacer transferencia** devuelve lo entregado y recupera el equipo anterior. Si das una de dos armas iguales, la otra sigue equipada. Un intento rechazado conserva la opción de deshacer.

Botín, Combate y Magia comparten una sola acción para deshacer. Desde **Combate → Deshacer acción** también podés revertir un cambio manual de estado, una modificación de recursos o un descanso. El registro se guarda con la partida. La opción de deshacer se pierde al cambiar de turno, cambiar de mapa o recargar.

El oro inicial es cero. Prepará las recompensas desde la reserva. Los cofres, las monedas y los inventarios se guardan con Ctrl+S. Transferir el último ejemplar de un objeto equipado lo desequipa automáticamente.

### Crear objetos y conjuros

Abrí **Biblioteca → Objetos y conjuros** en la historia correspondiente. Usá **Nuevo**, elegí la categoría y escribí el nombre. Para modificar una entrada, seleccionala en la lista superior. **Duplicar** permite crear una variante sin cambiar la original.

#### Armas, armaduras y escudos

- **Arma**. Elegí el tipo de daño, el atributo y la empuñadura. Escribí dados sin modificadores, por ejemplo `1d8`. Para un arma versátil indicá también los dados a dos manos, por ejemplo `1d10`. El bono mágico de 0 a 10 se suma al ataque y al daño.
- **Armadura**. Indicá la CA base de 1 a 30 y elegí si suma el modificador de Destreza completo, con un máximo de +2 o sin Destreza.
- **Escudo**. Elegí un bono de +1 a +10 a la CA. Al equiparlo se libera una mano o se retira el arma si requiere las dos.

Pulsá **Guardar en biblioteca**. Añadí la pieza desde la ficha y pulsá **Equipar → Aplicar cambios**, o entregala desde **Botín y cofres**. Pasá el puntero sobre el nombre para ver sus estadísticas. Editar la plantilla solo cambia las futuras entregas. Para actualizar una pieza existente, reemplazala por una nueva del catálogo.

#### Conjuros y consumibles

1. Indicá los dados (por ejemplo, `2d6+3`), el tipo de daño y la animación. Elegí daño directo, ataque contra CA con bono, salvación con CD para recibir la mitad del daño o curación. El ataque contra CA requiere una sola ficha.
2. Elegí una ficha o un área. El alcance se mide en pies hasta la ficha o el centro del área. En círculos, el tamaño es el radio. En cuadrados, es el lado. Los conos y las líneas parten del lanzador y usan el tamaño como longitud.
3. Si querés añadir un beneficio a los objetivos además de la tirada, elegí **Bendición** o **Acelerar** y su duración de 1 a 100 rondas. Reemplaza la concentración anterior. La animación se elige por separado.
4. Pulsá **Guardar en biblioteca**. Los conjuros de la historia aparecen en **Magia** para todas las fichas. Nivel 0 permite lanzar sin coste. Los niveles 1 a 9 gastan un espacio compatible durante el combate. La fórmula permanece fija al usar un espacio superior.
5. Para entregar un consumible, elegilo en el catálogo de la ficha o de **Botín y cofres**. En la ficha pulsá **Usar**, apuntá en el tablero y confirmá. Cada uso consume una unidad. **Deshacer** recupera la unidad y revierte sus efectos.

El catálogo admite 200 entradas por historia. Se guarda en `reglas.json` y viaja en el ZIP aunque no incluyas partidas. Editar un conjuro o consumible cambia sus próximos usos en esa historia. Usá **Ctrl+S** para guardar el encuentro, los inventarios y la concentración activa.

### Objetos mágicos y consumibles

En **Hoja → Inventario → Cristales, pociones y reliquias**, pulsá una ilustración para añadir el objeto. Pasá el cursor sobre ella para ver sus propiedades. El filtro **Magia** reúne los 16 objetos ilustrados. El peso se muestra como referencia.

| Objeto | Efecto | Uso |
| --- | --- | --- |
| Cristal brillante de escarcha | Estallido de hielo | 3 cargas |
| Amatista astral | Proyectil mágico | 2 cargas |
| Piedra solar | Bola de fuego | 1 carga |
| Cristal de savia | Curar heridas | 2 cargas |
| Varita de la tormenta | Relámpago | 3 cargas |
| Poción de luz lunar | 6d4+6 PG y luz durante 10 turnos | Un frasco |
| Elixir de luciérnagas | 4d4+4 PG, quita Envenenado y da luz durante 5 turnos | Un frasco |

Las cargas se comparten entre ejemplares del mismo tipo que lleva un personaje. Se recuperan con **Recursos → Descanso largo**. Los frascos luminosos funcionan incluso con los PG completos. La luz acompaña a la ficha y cubre cuatro casillas con visión dinámica, respetando los muros y el límite de luces del mapa. El descanso largo apaga el brillo.

**Equipo.** Hay una ranura para cada anillo, amuleto, par de botas, par de guantes, casco y capa. Al equipar una pieza se aplican sus modificadores sin alterar los atributos base. Las piezas que muestran **Vincular** ocupan uno de tres vínculos. Desequiparlas libera el vínculo. El anillo de sangre suma 2 a la CA y resta 2 a las salvaciones. Una vez vinculado, solo se retira rompiendo la maldición en el mercado por 50 de oro. Volver a equiparlo reactiva la maldición.

**Mercado mágico.** Abrí el icono de frasco en la barra lateral o entrá desde **Partida → Mercado mágico**. Seleccioná una ficha, visitá al alquimista o al orfebre y pulsá un objeto para ver su precio. Las compras descuentan oro de la ficha. Las ventas recuperan la mitad del valor. Desequipá la última unidad antes de venderla. **Botín aleatorio** añade un objeto a la reserva del máster y favorece las rarezas más comunes. Podés deshacer la última operación.

En **Hoja → Inventario**, agregá una poción, un pergamino o la capa de invisibilidad desde el catálogo. **Usar** aplica los cambios de la hoja. En combate solo puede actuar la ficha de turno.

- La poción selecciona al portador. Podés elegir otra ficha a 5 pies, incluso si está a 0 PG. Curación recupera 2d4+2 y Curación mayor 4d4+4, hasta el máximo de PG.
- Para un pergamino, apuntá a la ficha o al área en el mapa. Usa el nivel mínimo del conjuro y CD 13 cuando corresponde, sin requerir espacios ni conocer el hechizo.
- Confirmá con **Usar** en Magia. Esc antes de confirmar conserva la cantidad. **Deshacer** revierte la última aplicación y devuelve el consumible. Guardá con Ctrl+S.
- La capa se activa directamente y puede reutilizarse. Dura 600 turnos del portador, equivalentes a una hora de combate. Atacar, lanzar un conjuro o quitar la capa termina su efecto. Fuera del combate podés retirar la invisibilidad desde Estados.

Mesa para dirigir partidas de D&D. Abrí `godot/project.godot` con Godot 4.8 y ejecutá con F5.
El prototipo 2D usa GDScript y el renderizador de compatibilidad. No requiere PHP ni Apache.

Pasá el mouse sobre los iconos de la izquierda para ver sus nombres. Al elegir una herramienta, sus controles aparecen a la derecha sin mover el mapa. En **Partida** podés activar **Reducir animaciones** durante la sesión.

En Mapas elegí el escenario. En Personajes buscá una ficha y hacé clic sobre el mapa para colocarla. Esc cancela la colocación. Arrastrá con el botón izquierdo, desplazá el mapa con el derecho y usá la rueda para acercar. F vuelve a encuadrar.

Seleccioná una ficha para duplicarla, cambiar sus PG o quitarla con Supr. Cada mapa mantiene sus propias fichas y cuadrícula visual.

Hacé doble clic en una ficha en modo de movimiento o seleccioná **Hoja** en Personajes. Editá características, competencias, rasgos, equipo y repertorio. **Aplicar cambios** modifica solo esa ficha. **Esc** descarta el borrador. Después de aplicar, usá **Ctrl+S** para guardar la partida.

Los bonos de habilidad se calculan por atributo y nivel. Los hechizos marcados se habilitan en **Magia** y los espacios se editan en **Recursos**. Las fichas sin hoja usan el catálogo original.

En **Inventario** elegí equipo del catálogo, pulsá **Añadir al inventario** y **Equipar**. Podés alternar el uso a dos manos de la espada y el bastón. El escudo aporta 2 de CA y ocupa una mano. Si elegís equipo incompatible, se desequipa el anterior sin eliminarlo. **Quitar** elimina toda la pila. Los objetos de texto libre siguen siendo descriptivos.

El cálculo automático usa 10 + DES sin armadura, con CON adicional para la defensa sin armadura de Nixx. La armadura media limita DES a +2 y la pesada la ignora. **Usar CA base** conserva la defensa manual. Las armas del catálogo se consideran competentes y usan FUE, DES para el arco o la mejor de ambas para la daga. **Ataques originales** recupera los ataques originales con sus valores fijos. Al desequipar el arma queda el golpe desarmado de 1d4 + FUE tomado de Nixx. **Aplicar cambios** actualiza el combate y **Ctrl+S** guarda el equipo.

En **Partida** elegí una historia y pulsá **Nueva partida**. Al guardar por primera vez con Ctrl+S escribí un nombre único de hasta 80 caracteres. Podés crear tantas partidas como necesites. Las antiguas aparecen como **Partida 1**, **Partida 2**, etc.

- **Retomar** abre la partida seleccionada. Ctrl+S actualiza la mesa abierta aunque hayas seleccionado otra en la lista. Para guardar volvé a la historia de esa mesa.
- **Renombrar** cambia el nombre sin guardar cambios pendientes de la mesa. **Duplicar** crea una copia independiente de la última versión guardada. Para jugar en esa copia pulsá **Retomar**.
- **Eliminar** pide confirmación y mueve el archivo y su respaldo a `.papelera` dentro de `user://Biblioteca/<historia>/Partidas/`. Si eliminás la mesa abierta, queda en pantalla sin guardar. Para conservarla de nuevo usá Ctrl+S.
- Abrí **Partida → Papelera de la historia** para consultar las partidas eliminadas por fecha. **Restaurar** recupera la partida y su respaldo. Si el nombre ya existe, se añade un número. Pulsá **Retomar** para abrirla. Si aparece como incompatible, revisá los recursos de la historia antes de intentar recuperarla.
- **Eliminar definitivamente** pide una segunda confirmación y borra de la papelera la partida seleccionada y su respaldo. Esta operación es irreversible.

### Autoguardado y recuperación de la mesa

En **Partida → Autoguardado** elegí 1, 2, 5 o 10 minutos, o **Desactivado**. La preferencia inicial es 5 minutos y se conserva en el perfil local. El intervalo empieza al modificar la mesa. Solo se escriben cambios aplicados. Una copia automática no quita la marca de cambios pendientes ni reemplaza Ctrl+S.

Al iniciar, un aviso indica si hay copias pendientes. En **Partida**, elegí la historia, buscá la fecha y el nombre de la sesión y pulsá **Recuperar copia**. Si la última copia está dañada se intenta abrir el respaldo anterior. Revisá la mesa y usá **Ctrl+S** con un nombre nuevo. La partida original se conserva. Si faltan recursos, volvé a vincularlos desde Biblioteca.

Cada sesión guarda una copia y su respaldo en `Partidas/.recuperacion` dentro de su historia, incluso para una mesa sin nombre. Un guardado manual correcto retira la copia de esa sesión. Las sesiones que se cierran sin guardar pueden conservar copias anteriores. Seleccioná **Descartar** y confirmá para borrar una copia inactiva y su respaldo. Desactivar el autoguardado no elimina copias. Las copias no se incluyen en el ZIP. Guardá la mesa antes de exportar con partidas.

Los archivos mantienen nombres internos `mesa_N.json` y el guardado anterior se conserva como .bak. Arcanum copia las partidas globales compatibles sin borrar los originales ni reemplazar las existentes.

## Magia y habilidades

1. Abrí **Magia** con fichas en el mapa. Fuera de combate elegí al lanzador. En combate lanza la ficha de turno.
2. Elegí un poder y revisá la plantilla, los dados, el bono o la CD. Las distancias del panel están en pies. En mapas métricos se usan 1,5 m por cada 5 pies.
3. Hacé clic en la ficha o arrastrá sobre el tablero para apuntar. El círculo se mide por radio y el cuadrado por lado. El cono y la línea parten del lanzador. El ancho de línea es de 5 pies. El criterio de inclusión es el centro de la ficha.
4. Revisá los objetivos y pulsá cada nombre para excluirlo o incluirlo, incluso si es aliado. Pulsá **Lanzar**. El resultado queda en el registro privado. **Deshacer** revierte el último cambio de PG del grupo antes de cambiar de turno. Ctrl+S conserva los PG y el registro.

El área comparte una tirada de daño. Cada ficha hace su propia salvación con el modificador del atributo seleccionado. Un éxito reduce a la mitad redondeando hacia abajo. La curación respeta los PG máximos del catálogo. Los ataques contra CA admiten un único objetivo. Proyectil mágico concentra los tres dardos en una ficha.

El selector incluye poderes de la biblioteca original y plantillas nuevas. **Habilidad personalizada** permite elegir forma, tirada y resolución. El máster gestiona la cobertura. Los muros de visión no recortan las áreas. **Sonido** regula el volumen y **FX suaves** reduce la animación.

## Espacios, concentración y defensas

**Recursos** permite editar los espacios actuales y máximos de nivel 1 a 9 por ficha. Nocver y Soren empiezan con dos espacios de nivel 1 por su clase y nivel. El legado no tenía reservas de hechizos cargadas. Para probar Bola de fuego en combate, asigná al lanzador al menos un espacio de nivel 3 o superior. Fuera del combate, **Descanso largo** repone los espacios de la ficha y termina su concentración.

En combate, **Magia** elige el nivel disponible más bajo compatible. Podés elegir uno superior. Los dados se ajustan automáticamente en los conjuros con progresión. Se gasta un espacio por lanzamiento válido, aunque falle la tirada o haya varios objetivos. Los trucos, las habilidades y los lanzamientos fuera de combate no consumen espacios. Deshacer recupera también el espacio y la concentración anterior.

- **Bendición** suma 1d4 a los ataques y salvaciones de hasta tres fichas, más una por nivel adicional. Seleccioná las fichas con clics sucesivos.
- **Acelerar** suma 2 a la CA y da ventaja en salvaciones de Destreza. El máster administra el movimiento, la acción adicional y el letargo.
- Una nueva concentración sustituye la anterior. Ambas duran hasta diez rondas. El daño efectivo exige una salvación de Constitución contra la mayor entre CD 10 y la mitad del daño redondeada hacia abajo. Fallar, quedar a 0 PG, finalizar el encuentro o pulsar **Cortar concentración** termina el efecto.
- Cada ficha admite 13 tipos de daño. Tras la salvación, la resistencia reduce el daño a la mitad redondeando hacia abajo, la inmunidad lo anula y la vulnerabilidad lo duplica. Velkarith tiene resistencia necrótica de origen. El ajuste manual de PG no tiene tipo de daño.

Los recursos se guardan por ficha en cada mapa, incluso cuando dos fichas representan al mismo personaje.

## Estados y salvaciones de muerte

Seleccioná una ficha y pulsá **Estados** en la barra izquierda. También podés elegir otra ficha desde ese panel. Marcá la condición y asignale una duración. El valor 0 la mantiene hasta que la retires. Cada turno completado por esa ficha descuenta una unidad. Retroceder turnos no deshace efectos ni permite volver a tirar. Guardá con Ctrl+S para conservar también los contadores.

Al caer a 0 PG, tanto los PJ como los PNJ quedan inconscientes y pierden la concentración. Al comenzar su turno tiran automáticamente un d20 mientras sigan a 0 PG, sin estabilizar y con vida. La iniciativa y el registro muestran el resultado.

- Un total de 10 o más suma un éxito. Un 1 natural suma dos fallos. Un 20 natural recupera 1 PG.
- Tres éxitos estabilizan, tres fallos causan la muerte. Volver a recibir daño a 0 PG quita la estabilidad y añade un fallo, o dos si el impacto fue crítico.
- Recuperar PG limpia los contadores. Una ficha muerta requiere la acción explícita **Revivir**. Desde **Estados** también podés reiniciar o ajustar las tiradas y estabilizar. Los turnos de las fichas sin acciones se avanzan manualmente.

Las condiciones afectan ataques, salvaciones, movilidad, concentración y visión compartida. La invisibilidad oculta la ficha al visor de jugadores. Para mover una ficha inmovilizada como máster, mantené Mayús al arrastrar. Indicá quién hechizó a la ficha para impedir que dañe a ese personaje. El agotamiento admite seis niveles y baja un nivel con el descanso largo de una ficha viva.

El máster resuelve la distancia máxima de movimiento, el origen visible del miedo, la audición y las situaciones narrativas. La desventaja por miedo se aplica mientras la condición esté activa. No hay muerte instantánea por daño masivo.

## Combate

1. Colocá las fichas del encuentro. En **Combate** pulsá **Tirar iniciativa**. Cada ficha tira 1d20 y suma su modificador de Destreza. En empates se conserva el orden de colocación. Pasá el puntero por la lista para consultar la tirada.
2. El aro verde marca al atacante de turno. Elegí otra ficha en el mapa o la lista para marcar el objetivo en rojo. Elegí el ataque y hacé clic en **Atacar**. La tirada admite ventaja y desventaja.
3. El total debe igualar o superar la CA. Un 1 natural falla y un 20 duplica los dados de daño, sin duplicar el modificador. Los PG no bajan de cero. Podés deshacer el último daño antes de otro ataque o cambio de turno.
4. Usá **Siguiente turno** o **Anterior**. El cambio de ronda es automático. El máster decide el alcance, la cobertura, la cantidad de ataques y qué hacer con fichas a 0 PG. **Retirar** las saca del orden sin borrarlas. Para sumar una ficha nueva, seleccionala en el mapa y pulsá **Sumar**.
5. **Volver a la mesa** conserva el encuentro. Guardá con Ctrl+S para recuperar orden, ronda, turno, PG y las últimas 80 entradas del registro por mapa. **Finalizar** cierra el combate y mantiene los PG. El registro se reinicia al tirar una iniciativa nueva.

El catálogo contiene diez ataques de los cuatro PJ de la biblioteca original. Los PNJ no tenían ataques definidos. Para ellos, ajustá el bono y daño de **Ataque personalizado** antes de usarlo. Arranca en +0 y 1d6 y conserva el último ajuste utilizado por ficha. Se admiten expresiones como 2d6+3 y 1d8-1. El registro y las marcas de turno son privados del máster.

## Luces y visión compartida

1. Colocá al menos un PJ, por ejemplo Eirik, y abrí **Jugadores**. Desde **Luces** activá **Visión dinámica**. La opción comienza apagada en cada mapa. Los PNJ no dan visión.
2. Elegí **Nueva luz**, el tipo y el radio en casillas. Hacé clic en el mapa. Arrastrá el marcador para moverlo o seleccionalo para cambiar el tipo, la intensidad, el radio o el encendido. Desactivá **Animar** si preferís luz fija.
3. Pulsá **Dibujar muro** y arrastrá un segmento sobre la pared. Bloquea luz y visión. Para quitarlo pulsá **Borrar muro** y hacé clic en la línea. Al pulsar un tipo de luz volvés a **Colocar o mover**. Las paredes dibujadas en la imagen requieren trazado manual.
4. Volvé a la mesa y mové los PJ. Los jugadores ven la unión de sus campos de visión. Las luces aisladas fuera de alcance no descubren el mapa. Las zonas vistas solo por los PJ se vuelven a cubrir al alejarse. Las zonas reveladas manualmente siguen visibles aunque haya muros.

**Vista PJ** limita el alcance general. **En oscuridad** fija la distancia visible sin luz, con un mínimo de 0,55 casillas para ver la propia ficha. Ambas distancias se aplican a todo el grupo. Con **Ambiente** a partir del 75 % hay luz de día hasta el alcance general. Para ocultar una zona incluso dentro del campo de visión, desactivá la visión dinámica y usá la niebla manual. **Cubrir todo** también desactiva la visión dinámica.

Guardá con Ctrl+S para conservar la configuración, las fuentes y los muros de cada mapa. Se admiten 24 fuentes, 48 muros, 16 puertas y los primeros 24 PJ por mapa.

## Capas y elementos de entorno

Desde **Capas** en la barra izquierda, pulsá la miniatura del roble, arbusto, mesa, silla o niebla y hacé clic en el mapa. Podés arrastrar un objeto, elegirlo en la lista si está tapado, girarlo y ajustar su tamaño en casillas. Cambiá de capa con **Fondo**, **Objetos** o **Superior**. **Al frente** y **Al fondo** cambian el orden dentro de su capa. **Aplicar efectos** abre el panel con ese objeto seleccionado.

En **Capas** o **Efectos**, seleccioná un objeto de entorno, nota privada, área, puerta o cofre y usá **Copiar**; después pulsá **Pegar** y hacé clic en el mapa de destino. Una copia de cofre incluye sus objetos y oro. Las copias no heredan los vínculos de eventos del original. Las notas siguen siendo privadas. El portapapeles permite cambiar de mapa dentro de la misma partida y se vacía al abrir otra partida.

**Deshacer** y **Rehacer** abarcan la colocación y retirada de entorno, notas, áreas y puertas, y el pegado de cualquiera de esos elementos o de cofres. También abarcan el movimiento, tamaño, giro, capa, orden y texto del entorno, los efectos visuales de esos elementos y el bloqueo de puertas. En **Grupo y viajes** también se pueden deshacer y rehacer las copias y duplicaciones de fichas. Los historiales son independientes, conservan hasta 30 acciones y son temporales: el del tablero se limpia al cambiar de mapa y el del grupo al cerrar su panel. Si los elementos o el combate cambiaron por otra acción, Arcanum impide aplicar una versión obsoleta. Abrir o cerrar puertas y las consecuencias de sus eventos no forman parte de este historial. Fuera de los campos de texto, usá Ctrl+C, Ctrl+V, Ctrl+Z y Ctrl+Y.

Las seis casillas controlan la visibilidad por mapa. El fondo contiene el mapa y la decoración de base. Las áreas se dibujan debajo de los objetos. La capa de objetos incluye puertas y cofres. Sobre ella se dibujan las fichas y después la capa superior, donde se coloca la niebla mística por defecto. Ocultar una capa no elimina su contenido ni cambia las reglas de iluminación o combate.

Con **+ Nota privada**, hacé clic en el mapa y escribí hasta 160 caracteres. Las notas solo aparecen en la mesa del máster. Se guardan dentro de las partidas y se incluyen al exportarlas. El ZIP con partidas es para trasladar la campaña completa y puede contener secretos del máster.

## Áreas de efectos

1. Abrí **Efectos** y pulsá **Mano alzada**, **Círculo** o **Cuadrado**.
2. Elegí un efecto y arrastrá en el mapa. A mano alzada, recorré el perímetro sin cruzar el trazo. El contorno se cierra al soltar. El círculo se dibuja desde el centro y el cuadrado desde una esquina hacia la opuesta.
3. Hacé clic en el área o pulsá su botón en **Áreas del mapa** para cambiar el efecto o pulsar **Eliminar área**. Esc cancela el dibujo en curso.

Los efectos están dibujados en vista cenital. El fuego se concentra en el centro y despide brasas en todas las direcciones. Las áreas son visuales y permanecen en el terreno aunque se muevan las fichas. Para detener la animación, activá **Partida → Reducir animaciones**. Cada mapa admite hasta 40 áreas y 120 elementos de entorno, incluidas las notas.

## Puerta de roble y efectos visuales

1. En la barra izquierda, abrí **Efectos** y elegí **Colocar puerta de roble**. También podés empezar desde **Iluminación → Puerta de roble…**.
2. Arrastrá de una jamba a la otra para definir el ancho y la orientación. La primera marca es la bisagra. Podés trazar la puerta en un hueco o directamente sobre un tramo recto de muro.
3. La puerta empieza cerrada con llave. Seleccionala en **Efectos**, pulsá **Desbloquear** y después **Abrir**. Una vez desbloqueada, el doble clic alterna entre abierta y cerrada. Para volver a bloquearla, cerrala primero.
4. Con **Visión dinámica** activa, la puerta cerrada bloquea la visión de los PJ y la luz. Abrirla deja pasar ambas por el vano, según su alcance. **Retirar puerta** conserva el muro original. Las zonas reveladas a mano siguen visibles.

Para aplicar un efecto, abrí **Efectos**, hacé clic en una ficha, un cofre, una puerta o un elemento de entorno y elegí **Fuego**, **Escarcha**, **Veneno**, **Aura arcana** o **Marca dorada**. Cada objeto admite un efecto visual a la vez. Elegir otro lo reemplaza. **Quitar efecto** lo borra. Los efectos acompañan al objeto y respetan la visibilidad del visor. Los PG, las condiciones de combate y las fuentes de luz se controlan por separado.

Guardá con **Ctrl+S** para conservar las puertas, el entorno, las notas, la visibilidad de las capas y los efectos de cada mapa. Para trasladarlos, incluí las partidas en el ZIP.

## Niebla de guerra

En **Jugadores**, **Abrir visor** crea una ventana independiente. El visor respeta la niebla y la iluminación y oculta controles, nombres y PG. Activá **Pausar proyección** para ponerlo en negro mientras preparás la escena.

El rectángulo verde de la miniatura marca la zona proyectada. La miniatura es privada y muestra el mapa sin niebla. Arrastrá sobre ella para mover el centro o usá la rueda y el deslizador para ajustar el zoom entre 100 % y 800 %. **Copiar mi vista** adapta el encuadre del máster una sola vez a las proporciones del visor. **Mapa entero** restablece el encuadre. Al cambiar de mapa se centra la cámara conservando el zoom.

1. Pulsá **Niebla** y elegí **Revelar** u **Ocultar**. Cada mapa sin estado previo empieza cubierto, incluidas las partidas antiguas.
2. Arrastrá con el pincel circular o el rectángulo. Al soltar, el visor se actualiza. Esc descarta un trazo sin terminar y vuelve a la mesa.
3. Usá **Cubrir todo**, **Revelar todo** o Ctrl+Z para deshacer hasta 20 cambios de niebla mientras seguís en el mapa. El control de oscuridad afecta solo al máster.
4. Guardá con Ctrl+S. Cada mapa conserva su propia máscara dentro de la partida. El historial de deshacer y la pausa son temporales.

## Cuadrícula y mediciones

En **Cuadrícula** elegí **Calibrar con 3 casillas**. Arrastrá desde una intersección de la cuadrícula dibujada en el mapa hasta la tercera intersección horizontal. Con zoom podés afinar el punto de partida. El tamaño y los desplazamientos X e Y se expresan en píxeles de la imagen original. También podés escribirlos a mano.

- La cuadrícula es cuadrada. Cada mapa nuevo empieza con 12 columnas y 5 pies por casilla. Para usar metros, elegí Metros y escribí la escala deseada. Cambiar la unidad conserva el número.
- El interruptor Cuadrícula controla la visibilidad. Alinear fichas y medidas funciona incluso con las líneas ocultas. En mapas de partidas anteriores el ajuste comienza desactivado para conservar las ubicaciones libres.
- En **Mediciones** elegí Distancia, Círculo, Rectángulo o Cono. Arrastrá sobre el mapa. Con el ajuste activo se usan centros de casilla, salvo el rectángulo, que usa vértices. Mantené Mayús para medir libremente. Esc o Limpiar vuelve a mover fichas.
- Distancia usa la línea recta salvo que actives Diagonal de 1 casilla. El círculo se traza por radio, el rectángulo por esquinas opuestas y el cono desde el vértice hasta el centro de una base tan ancha como su longitud. Las áreas son geométricas y se expresan en unidades cuadradas.
- Guardar conserva los ajustes de cada mapa de la partida. El último trazo es temporal.

## Compilar para Windows x64

Cerrá Arcanum y ejecutá `Compilar.cmd` desde la raíz. Usa Godot 4.8 de Steam y sus plantillas de exportación. Para otra instalación, definí la variable de entorno `GODOT_EXE` con la ruta completa al editor. El parámetro `--auto` evita la pausa final.

Abrí `build/windows/Arcanum.exe`. El ejecutable incluye los recursos y usa ANGLE sobre Direct3D 11. Los registros de importación y exportación quedan junto al ejecutable.

## Catálogo incluido

La mesa ofrece 18 mapas cenitales en formato 16:9. El terreno adicional también admite fichas, luces y niebla. Las 16 vistas en perspectiva y variantes retiradas quedan fuera del selector para partidas nuevas. Se conservan como recursos de compatibilidad.

Al abrir una escena anterior, Arcanum adapta las posiciones y la cuadrícula al nuevo lienzo. La zona ampliada empieza cubierta por la niebla. El cambio queda en la partida al guardar. La biblioteca reconoce los archivos originales por su contenido y muestra la versión panorámica sin sobrescribirlos. Los mapas importados por el máster conservan su formato.

Godot usa los mapas y 18 personajes de `godot/assets/catalog.json` y las plantillas de `godot/assets/hojas.json`. La biblioteca local admite nuevos recursos sin recompilar. Verificá los permisos de distribución del arte antes de publicarlo.

Los datos originales para comprobar las cuatro fichas revisadas están en `godot/tests/fichas_originales.json`. El paquete de Windows excluye la carpeta de pruebas.

## Pruebas desde la raíz

Con el ejecutable del motor disponible como `godot`, ejecutar en orden.

```powershell
godot --headless --path godot --import
godot --headless --path godot --script "$PWD/.agent/skills/godot-testing/scripts/smoke.gd"
godot --headless --path godot --script res://tests/mesa_test.gd
godot --headless --path godot --script res://tests/panorama_test.gd
godot --headless --path godot --script res://tests/hoja_test.gd
godot --headless --path godot --script res://tests/armeria_test.gd
godot --headless --path godot --script res://tests/biblioteca_test.gd
godot --headless --path godot --script res://tests/recuperacion_test.gd
godot --headless --path godot --script res://tests/autoguardado_test.gd
godot --headless --path godot --script res://tests/zip_test.gd
godot --headless --path godot --script res://tests/busqueda_test.gd
godot --headless --path godot --script res://tests/cuadricula_test.gd
godot --headless --path godot --script res://tests/niebla_test.gd
godot --path godot --script res://tests/niebla_test.gd -- --captura
godot --path godot --script res://tests/luz_test.gd -- --captura
godot --path godot --script res://tests/efectos_test.gd -- --captura
godot --path godot --script res://tests/capas_test.gd -- --captura
godot --path godot --script res://tests/mezcla_test.gd -- --captura
godot --path godot --script res://tests/cronicas_test.gd -- --captura
godot --path godot --script res://tests/combate_test.gd -- --captura
godot --path godot --script res://tests/magia_test.gd -- --captura
godot --path godot --script res://tests/recursos_test.gd -- --captura
godot --path godot --script res://tests/editor_test.gd -- --captura
godot --path godot --script res://tests/permisos_test.gd -- --captura
godot --path godot --script res://tests/red_test.gd -- --captura
godot --path godot --headless --script res://tests/audio_red_test.gd
godot --path godot --script res://tests/chat_test.gd -- --captura
godot --path godot --script res://tests/estados_test.gd -- --captura
```
