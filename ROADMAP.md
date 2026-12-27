# Arcanum · Roadmap de la mesa del máster

El objetivo es preparar, dirigir y trasladar una campaña completa desde la aplicación de Windows. Las etapas están ordenadas por dependencia y por el impacto de un fallo durante una partida.

## Estado de la mesa

Las casillas marcadas indican funciones implementadas en Godot. Las abiertas indican trabajo pendiente o una prueba que todavía hay que realizar. La etapa 0 está entregada, la etapa 1 está validada en una simulación de instalación limpia, las etapas 2 y 3 tienen sus funciones implementadas y la etapa 4 ya permite jugar en red local con invitaciones individuales. Se mantienen los valores actuales de las cuatro fichas revisadas.

**Etapa 5 completada mediante pruebas aisladas.** Autoguardado, historial de versiones, continuidad entre mapas, encuentros, equipamiento, eventos, diario, edición del tablero, atajos y búsqueda implementados. Las tres validaciones físicas quedan aplazadas.

| Área | Disponible | Falta o requiere atención |
|---|---|---|
| Biblioteca | 18 mapas cenitales en 16:9 y 18 personajes disponibles. Búsqueda por nombre, tipo, etiquetas y formato, miniaturas persistentes, importación, archivo, restauración, identificadores permanentes y recuperación de faltantes. | Revisión gráfica realizada con el paquete de Windows. |
| Tablero | Cuadrícula, mediciones, fichas, cofres, niebla, luces, muros, puertas, entorno, capas, notas privadas, áreas de efectos y visor independiente. | Probar una sesión completa con escenas en dos monitores físicos. |
| Dirección | Perfiles, seguimiento del turno, encuadre de acciones, pausa, monitor seleccionable y proyección experimental de imagen y mezcla pública estéreo mediante una pestaña de Chrome. | Validar una sesión completa con dos monitores físicos y escalados distintos. |
| Reglas | Iniciativa, daño, condiciones, salvaciones de muerte, concentración, equipo, consumibles y transferencias de botín con registro y deshacer. Editor por historia con exportación ZIP. | Se conservan los valores provisionales por decisión del máster. El editor permite crear consumibles, conjuros, armas, armaduras y escudos. |
| Campañas | Partidas con nombre, duplicación, papelera por historia con restauración y borrado definitivo, respaldo anterior, ZIP con partidas opcionales, vista previa y elección del nombre de la copia. | Traslado validado con dos perfiles locales aislados. |
| Juego remoto | Invitaciones individuales, conexión cifrada, visor público, mezcla estéreo, chat general y privado, permisos de escritura y movimientos validados por el máster. | Comprobar privacidad del chat y continuidad del audio entre equipos físicos. |
| Narración | Crónica privada, pistas e ilustraciones por escena, mezcla independiente de música, ambiente y efectos por mapa. | — |

## 0 · Biblioteca local entregada

- [x] **Biblioteca** en la barra superior permite seleccionar varios archivos y abrir la carpeta de destino. Las copias viven en `user://Biblioteca/` fuera del ejecutable.
- [x] Mapas, Personajes e Ilustraciones admiten PNG, JPG, JPEG y WebP de hasta 8192 px por lado. Audio admite MP3, WAV y Ogg Vorbis.
- [x] Los retratos se importan como PNJ o PJ. Cada ficha parte de nivel 1, CA 10, 10 PG y atributos 10. El máster edita la hoja con doble clic. Las ediciones de una ficha pertenecen a la partida.
- [x] Archivar oculta el recurso del listado y conserva las referencias. Restaurar lo devuelve. El catálogo incluido sigue disponible sin PHP. El índice `recursos.json` de cada historia vincula los identificadores permanentes con los archivos locales. Incluilo en los respaldos.
- La biblioteca de Windows se encuentra normalmente en `%APPDATA%\Godot\app_userdata\Arcanum\Biblioteca`. Para respaldar una campaña copiá la carpeta de datos de Arcanum completa con la aplicación cerrada.

## 1 · Proteger las campañas y agilizar la preparación

- [x] Organizar recursos en carpetas por historia y migrar las importaciones anteriores.
- [x] Crear, editar, duplicar, archivar y restaurar PJ y PNJ desde la biblioteca. Guardar plantillas desde el tablero y cambiar el retrato y su encuadre.
- [x] Quitar mapas desde la lista lateral con confirmación o desde Biblioteca → Mapas. Restaurarlos desde Archivados. Conservar el archivo, las escenas, la mesa abierta y el último mapa disponible de cada historia.
- [x] Buscar por nombre dentro de la categoría activa del panel lateral.
- [x] Guardar, renombrar y duplicar partidas. Recuperarlas desde la papelera de cada historia o eliminarlas definitivamente.
- [x] Exportar e importar ZIP con partidas opcionales. Se reasignan las referencias de las partidas importadas a los recursos de la copia.
- [x] Asignar identificadores permanentes a mapas, personajes, ilustraciones y audio. Conservar las claves internas anteriores, leer partidas por nombre de archivo y guardar por identificador. El índice viaja en el ZIP.
- [x] Detectar archivos faltantes, indicar cuál impide retomar la partida y ofrecer **Volver a vincular** en Biblioteca. Se copia el archivo elegido con la misma extensión a la ubicación esperada. Una importación normal no ocupa ese nombre reservado.
- [x] Filtrar la Biblioteca por categoría, PJ/NPC, nombre visible o de archivo, formato y varias etiquetas. Editar etiquetas por recurso y conservarlas al importar y exportar historias.
- [x] Guardar miniaturas por historia, reutilizarlas al reiniciar y regenerarlas ante cambios de imagen, encuadre o daños en la caché. Excluir la caché de los ZIP.
- [x] Mostrar la historia, el detalle de recursos y las partidas antes de extraer el ZIP. Validar las referencias y admitir ZIP anteriores sin índice.
- [x] Resolver nombres repetidos con una copia numerada, otro nombre libre o cancelación. Bloquear destinos ocupados, rutas duplicadas dentro del ZIP y cambios del archivo tras la vista previa.

- [x] **Cierre de etapa mediante simulación de instalación limpia.** Crear un PNJ y dos fichas independientes, renombrar el mapa en disco, volver a vincularlo y exportar con partidas. Importar únicamente el ZIP en un perfil vacío, sin biblioteca anterior. Comprobar mapa, retrato, plantilla, PG, crónica, pista ilustrada y audio locales. Retirar el ZIP y reabrir la partida original y la modificada tras reiniciar. Prueba reproducible con `ProbarTraslado.ps1` sobre el paquete de Windows en cuatro procesos de Godot 4.8. [Guía de traslado](TRASLADO.md).

## 2 · Escenarios y narrativa

- [x] Ampliar los 18 mapas cenitales activos a 16:9 y actualizar las miniaturas. Adaptar las coordenadas, la cuadrícula y la niebla al abrir escenas antiguas. Conservar los recursos retirados para partidas anteriores.

- [x] Usar muros, luces y niebla para controlar la visibilidad. Proyectar una ilustración en el visor independiente.
- [x] Reproducir y detener una pista de audio. Ajustar el volumen de los efectos de magia.
- [x] Separar 15 pistas en Música, Ambiente y Efectos con botones de reproducción directa y permitir clasificar el audio importado.
- [x] Colocar puertas de roble en un hueco o sobre un muro, abrir, cerrar, bloquear, desbloquear y retirar. El estado controla la visión dinámica y la luz. Se conservan los muros y la niebla manual.
- [x] Abrir **Efectos** desde la barra izquierda y aplicar o quitar fuego, escarcha, veneno, aura arcana y marca dorada desde el panel derecho. Las fichas, los cofres, las puertas y los cinco elementos de entorno guardan su efecto visual en la partida.
- [x] Colocar, mover, girar, redimensionar y ordenar roble milenario, arbusto, mesa, silla y niebla mística en vista cenital.
- [x] Controlar por mapa las capas de fondo, objetos, fichas, superior, áreas y notas privadas. Mostrar las notas solo en la mesa del máster.
- [x] Dibujar áreas a mano alzada, en círculo y en cuadrado, cambiar su efecto y eliminarlas. Animar llamas con brasas, cristales y copos de hielo, vapor con burbujas, aura arcana y destellos dorados. Respetar **Reducir animaciones**.
- [x] Incorporar La Voz de Aureon, la guía de PNJ y las mecánicas de Ostenwold de las crónicas originales. Permitir añadir archivos MD/TXT a la crónica privada de cada escena.
- [x] Preparar y guardar pistas con texto, ilustración o ambos. Publicar solo el contenido elegido, conservar la crónica y las referencias del máster fuera del visor y retirar la publicación al cambiar de mapa.
- [x] Adaptar los efectos del tablero a la vista cenital, con fuego centrado, brasas radiales, escarcha, burbujas, niebla, antorchas y partículas de magia sin desplazamiento vertical de vista frontal.
- [x] Separar música, ambiente y efectos con volumen, silencio, bucle, fundido y reproducción al entrar configurables por canal. Guardar la selección por mapa.

- [x] **Cierre de etapa.** Abrir una puerta, revelar una sala, reproducir ambiente y mostrar una pista sin exponer notas ni perder el encuadre.

## 3 · Reglas y dirección de encuentros

- [x] Registrar tiradas de combate, daño y uso de conjuros. Guardar el turno, la ronda y el registro del encuentro.
- [x] Deshacer la última acción en los casos cubiertos de combate, magia y consumibles. Las pruebas incluyen recuperar una poción y revertir el daño y el consumo de un pergamino.
- [x] Transferir objetos y monedas entre fichas, cofres y reserva.
- [x] Registrar transferencias de objetos y oro por escena. Deshacer el último movimiento entre fichas, cofres y reserva, incluida la restitución del equipo.
- [x] Comprobar la recuperación de costes y efectos al deshacer acciones de combate, conjuros, consumibles, ajustes de estados y recursos y descanso. Las pruebas cubren concentración, espacios, agotamiento, PG y salvaciones de muerte.
- [x] Crear armas, armaduras y escudos por historia. Conservar sus valores al entregarlos, equiparlos y trasladar la partida por ZIP.
- [x] Editar objetos consumibles y conjuros desde la biblioteca con dados, tipos de daño, alcance, concentración y efectos validados. Reutilizar las reglas de combate existentes.
- [x] Comparar los cuatro originales con las hojas incluidas y las plantillas de la biblioteca. Conservar las notas en Habilidades y mostrar los valores pendientes en Características.
- [x] Conservar por ahora los cinco atributos provisionales y los PG actuales por indicación del máster. Mantener las notas por si se revisan más adelante.

- [x] **Prueba de cierre de etapa.** Ejecutar un encuentro con un objeto y un hechizo creados en la aplicación, guardar a mitad de ronda y recuperar el mismo estado al volver.

### Comparación de las fichas originales

Las fichas JSON originales coinciden con las primeras versiones de Git (`bff9151` para Brok y `0ffe6f2` para los demás). Las anomalías ya estaban en esas fuentes. Se verificaron los seis atributos por ficha, PG, CA, clase, nivel, inventario y rasgos. Las fichas incluidas conservan los valores de origen en las notas para los atributos fuera del intervalo de 1 a 30.

| Original | Atributos fuera de rango | Valor jugable | PG actuales / máximos de origen | Máximo en la plantilla | CA |
|---|---|---|---|---|---|
| [Brok](godot/tests/fichas_originales.json) | Constitución −1 y Sabiduría −1 | 10 en ambos | 18 / 10 | 18 | 11 |
| [Skritch Juntahuesos](godot/tests/fichas_originales.json) | Fuerza 108 | 10 | 52 / 10 | 52 | 14 |
| [Velkarith](godot/tests/fichas_originales.json) | Sabiduría 1618 | 10 | 185 / 10 | 185 | 17 |
| [Xar’Vekh](godot/tests/fichas_originales.json) | Fuerza 1014 | 10 | 142 / 10 | 142 | 18 |

La importación ya usaba el mayor de los dos valores de PG para evitar que los actuales superaran el máximo. Se conserva ese criterio, la resistencia necrótica de Velkarith y la clase «Nicromante» tal como aparece en su original. No se dedujeron puntuaciones a partir de cifras concatenadas o posibles modificadores. La revisión no reescribe plantillas ni partidas.

## 4 · Juego remoto, si la mesa lo necesita

- [x] Configurar participantes por partida y propiedad por ficha colocada desde **Partida → Permisos y fichas**. Reservar al máster las fichas nuevas, duplicadas y anteriores sin asignar.
- [x] Permitir consultar nombre y PG propios y autorizar el movimiento por separado. Revocar permisos en todas las escenas al retirar al jugador o pasarlo a observador.
- [x] Probar localmente las vistas de jugador y observador con niebla, invisibilidad, pausa y publicación. Verificar turnos, reasignación, guardado y traslado por ZIP.
- [x] Alojar por IPv4 en la interfaz elegida y autenticar por invitación individual mediante WebSocket sobre TLS. El rol se resuelve en la partida del máster. Revocar y renovar accesos sin guardar secretos en el ZIP.
- [x] Sincronizar el visor público, las pistas, las ilustraciones, la pausa y los datos de fichas propias. Validar movimientos en el anfitrión. Los observadores tienen acceso de lectura.
- [x] Transmitir la mezcla de música, ambiente y efectos por la conexión autenticada, incluidas pistas importadas. Incorporar a jugadores y observadores al audio en curso con volumen y silencio locales.
- [x] Mantener privadas la preescucha de Biblioteca y la magia oculta. Verificar el audio durante la pausa visual, la revocación y la reconexión, y medir la señal recibida entre dos procesos con salida simulada.
- [x] Comprobar reconexión manual, rechazo de órdenes duplicadas o de sesiones anteriores y revocación por cambio de rol. Comparar imágenes antes y después de editar una crónica privada y de cubrir el mapa.
- [x] Probar un jugador y un observador simultáneos en bucle local y ejecutar el anfitrión y un cliente gráfico en dos procesos independientes del mismo equipo.
- [x] Añadir chat de mesa con autor y rol validados por el anfitrión, contador de mensajes pendientes y mensajes privados entre el máster y cada participante.
- [x] Permitir escribir a jugadores y dejar a observadores en lectura por defecto. Permitir al máster cambiar la escritura por participante sin afectar el movimiento. Mantener estas restricciones al reconectar con la misma invitación.
- [x] Comprobar el aislamiento del canal privado, el bloqueo del envío al desconectarse el destinatario y la eliminación del historial local al cerrar la conexión. Probar chat, audio y movimiento entre dos procesos gráficos.
- [x] Añadir **Diagnóstico** en Juego en red y verificar tres procesos gráficos simultáneos en una computadora con `godot/tests/lan_tres.gd`. Dos conexiones autenticadas, movimiento del jugador visible al observador, movimiento del observador rechazado y pausa sincronizada. El jugador recibió 56 bloques de audio y el observador 52, ambos con señal en salida simulada. Dos mensajes públicos para ambos, dos privados solo entre jugador y máster. Escritura del observador habilitada y retirada en vivo.

## 5 · Gestión de campañas y automatización de la mesa

**Orden de desarrollo.** Empezar por autoguardado y recuperación (5.6), continuar con el grupo entre mapas (5.1), encuentros (5.2), equipo (5.4), eventos (5.3) y diario (5.5). Completar después las mejoras de comodidad de 5.6.

### 5.1 · Continuidad entre mapas

- [x] Trasladar una ficha, una selección o el grupo entero conservando atributos, inventario, equipo, estados, recursos y permisos sin duplicar personajes.
- [x] Definir entradas y salidas. Conectar puertas, escaleras y portales con otros mapas y recordar la última posición del grupo.

### 5.2 · Preparación de encuentros

- [x] Guardar encuentros reutilizables en la biblioteca de cada historia y en su ZIP. Desplegar grupos con posiciones iniciales y enemigos ocultos.
- [x] Preparar oleadas por ronda, adelantar refuerzos y entregar oro y objetos a la reserva. Estimar la dificultad según los PG del grupo y los enemigos.
- [x] Reiniciar solo los enemigos y las oleadas del encuentro sin perder el progreso del resto de la partida ni duplicar recompensas.

### 5.3 · Automatización de escenarios

- [x] Crear eventos sin programar, manuales o automáticos, únicos o repetibles. Permitir que el máster los suspenda y guardar cuáles se ejecutaron.
- [x] Al entrar en una zona o mapa, revelar una sala o mostrar una ilustración. Al abrir una puerta o cofre, reproducir un sonido o activar una trampa.
- [x] Hacer aparecer refuerzos en una ronda, desbloquear una salida al derrotar a un jefe y encender luces mediante una palanca.

### 5.4 · Equipamiento avanzado

- [x] Añadir ranuras para anillo, amuleto, botas, guantes, casco y capa. Mostrar rareza, descripción, valor y peso de los 16 objetos ilustrados.
- [x] Aplicar bonificaciones a atributos, iniciativa y salvaciones, resistencias e inmunidades. Gestionar cargas, habilidades activables, maldiciones y vinculación.
- [x] Generar botín aleatorio ponderado por rareza y permitir compra y venta con el alquimista y el orfebre.

### 5.5 · Diario de campaña

- [x] Registrar sesiones en orden cronológico, calendario gregoriano, paso del tiempo y resumen de la última sesión. El diario privado se guarda con la partida y se traslada al incluir partidas en el ZIP.
- [x] Gestionar misiones principales y secundarias con objetivos activos, completados y fallidos. Guardar la información privada con la partida e incluirla al exportar partidas en el ZIP.
- [x] Mantener un registro de PNJ conocidos y relaciones entre personajes y facciones. Separar la información privada de la compartida y publicar explícitamente una copia autorizada en el visor.

### 5.6 · Seguridad y comodidad del máster

- [x] Lanzar hasta 20 dados combinados con modificador, tirada porcentual, animación simultánea, resultados individuales y total. Mantener el acceso rápido D20 y la pausa del visor.

- [x] Configurar autoguardado cada 1, 2, 5 o 10 minutos o desactivarlo. Recuperar una mesa sin reemplazar la partida manual. Verificado con dos procesos del paquete de Windows, copia dañada, respaldo anterior y reanudación del autoguardado.
- [x] Consultar y abrir hasta 20 versiones anteriores por partida como una partida nueva. El historial local acompaña a la papelera y se elimina con la partida al borrarla definitivamente.
- [x] Seleccionar, mover, copiar, pegar y duplicar varias fichas. Deshacer y rehacer hasta 30 movimientos sin salir del panel Grupo y viajes.
- [x] Ampliar deshacer y rehacer a la edición de entorno, notas, áreas y puertas, y a las copias de fichas. Copiar y pegar también entorno, notas, áreas, puertas y cofres; conservar el carácter privado de las notas y no duplicar vínculos de eventos.
- [x] Configurar atajos de teclado y buscar recursos y acciones desde un buscador global. Rechazar conflictos, conservar la configuración local y abrir los recursos en Biblioteca.

- [x] **Cierre de etapa mediante prueba aislada.** Recuperar una copia automática, trasladar al grupo, desplegar un encuentro con un evento y equipo avanzado, registrar la sesión y trasladarla por ZIP. Comprobar la vista lógica del jugador y comparar el renderizado público antes y después de editar un secreto. La recuperación también se verificó en dos procesos separados; las pruebas físicas siguen aplazadas.

## 6 · Visor móvil y aplicación web instalable

**Orden de desarrollo.** Resolver primero el acceso seguro desde la LAN y la instalación (6.1); continuar con el visor y el audio (6.2), y después incorporar las funciones de jugador (6.3). Cerrar la etapa con pruebas en celulares físicos (6.4). Reutilizar el visor público y los permisos de la mesa en red existentes.

### 6.1 · Acceso e instalación como PWA

- [ ] Servir la aplicación web desde la computadora del máster para los celulares de la misma red local. Mostrar un enlace y un código QR de invitación individual, con revocación y renovación desde la mesa.
- [ ] Resolver el acceso mediante HTTPS de confianza en celulares, sin pedir que se ignoren advertencias de seguridad. Documentar la configuración y las limitaciones de la solución elegida; comprobar que la conexión y la instalación funcionen tanto en Android como en iPhone.
- [ ] Añadir manifiesto, iconos y recursos necesarios para instalar Arcanum en la pantalla de inicio. Abrir la aplicación instalada con presentación independiente a pantalla completa, respetando las áreas seguras y las limitaciones del sistema y navegador.
- [ ] Preparar el inicio de la aplicación instalada sin conexión y mostrar cómo volver a conectarse. Mantener disponible la interfaz básica sin almacenar secretos de la campaña ni contenido privado en la caché compartida.

### 6.2 · Visor de mesa en el celular

- [ ] Mostrar el mapa público, la niebla y la visibilidad, las pistas, las ilustraciones y la pausa, sin exponer notas ni contenido privado del máster.
- [ ] Adaptar la interfaz a pantallas pequeñas, orientación vertical y horizontal, áreas seguras y controles táctiles de zoom y desplazamiento.
- [ ] Reproducir la mezcla pública de música, ambiente y efectos, con volumen y silencio locales. Solicitar la interacción necesaria para activar el audio y recuperar la reproducción al volver a la aplicación cuando el sistema lo permita.
- [ ] Informar el estado de conexión y permitir la reconexión tras una interrupción, suspensión o cambio de red, recuperando la vista y el audio vigentes.

### 6.3 · Funciones de jugador

- [ ] Autenticar a cada participante con su invitación y aplicar el rol y los permisos definidos por el máster. Los observadores conservan acceso de lectura salvo los permisos expresamente concedidos.
- [ ] Incorporar el chat público y privado con el máster, con indicador de mensajes pendientes y las mismas restricciones de escritura y privacidad que la mesa en red.
- [ ] Permitir consultar el nombre y los PG de las fichas propias autorizadas y solicitar su movimiento mediante controles táctiles. El anfitrión valida cada movimiento y conserva la autoridad sobre la partida.
- [ ] Reflejar los cambios de permisos y la revocación durante la sesión, impedir órdenes anteriores o duplicadas y limpiar los datos de sesión al desconectarse.

### 6.4 · Cierre y validación

- [ ] Probar la instalación desde el navegador y la apertura desde la pantalla de inicio en Android e iPhone físicos. Verificar presentación, orientación, áreas seguras, actualización y reapertura sin conexión.
- [ ] Jugar una sesión con varios celulares y un cliente existente: comprobar imagen, audio, chat privado, fichas, movimiento autorizado, observadores y cambios de permisos. Verificar corte y reconexión, suspensión y retorno a primer plano.
- [ ] Comparar lo recibido en los celulares antes y después de editar secretos del máster; comprobar que una invitación revocada no permite volver a entrar. Registrar las limitaciones de cada plataforma y navegador.

## Verificación para cada entrega

- [x] Abrir las cuatro fichas en la prueba gráfica, verificar los avisos y conservar las notas tras editar los atributos. Arrancar el ejecutable con una copia de la biblioteca y comprobar que las 18 plantillas y las dos partidas permanecen idénticas byte por byte.
- [x] Crear y editar un consumible y un conjuro, validar dados y tipos, usar y deshacer, recuperar el turno, registro, PG, inventarios, concentración y espacios y comprobar el catálogo tras importar el ZIP.
- [x] Medir la señal simultánea de los tres canales con la salida silenciada, comprobar el silencio independiente, los fundidos y la recuperación de audio por ZIP. Verificar en el visor que el ambiente continúa al mostrar y retirar una pista.
- [x] Revisión actual · Las 34 pruebas de `godot/tests` pasaron con Godot 4.8 en modo sin interfaz. Repetirlas en cada entrega. Este modo omite las comprobaciones que requieren una pantalla.
- [x] Abrir dos partidas anteriores sobre una copia temporal, guardarlas en espacios nuevos y comparar el estado completo después de recargarlas.
- [x] Simular un mapa renombrado y un retrato perdido, recuperar ambos y comprobar la importación ZIP como segunda historia. Probar también un mapa ausente antes de la migración y la lectura del respaldo anterior.
- [x] Exportar con `Compilar.cmd` y arrancar `build/windows/Arcanum.exe` sin interfaz sobre una copia de la biblioteca. Se creó el índice y las dos partidas conservaron su contenido byte por byte.
- [x] Exportar las dos partidas anteriores desde una copia temporal, previsualizar el ZIP, importarlo con un nombre personalizado y comprobar las referencias a mapas y personajes. Probar cancelación, copia numerada, destinos ocupados y ZIP sin índice.
- [x] Verificar filtros combinados, etiquetas independientes por historia, traslado por ZIP y regeneración de miniaturas dañadas. En dos arranques del ejecutable sin interfaz se generaron y se reutilizaron 58 de 58 miniaturas. Las dos partidas permanecieron intactas.
- [x] Verificar en Godot el panel de efectos y el visor gráfico con la puerta cerrada y abierta. Comprobar el bloqueo de la luz, el paso por un muro, la recuperación de la partida y el traslado de puertas y efectos por ZIP.
- [x] Comprobar gráficamente la animación y comparar el visor con notas privadas activadas y desactivadas. Verificar guardado, recarga y traslado por ZIP de objetos, áreas y capas ocultas.
- [x] Comparar el visor antes y después de editar notas y borradores privados, verificar la pausa y el cambio de escena, y comprobar que las ilustraciones quedan vinculadas a la copia al importar un ZIP con partidas.
- [x] Revisar visualmente la lista de mapas, filtros, miniaturas, vista previa ZIP y selector de **Volver a vincular** cargando el paquete integrado en Arcanum.exe con Godot 4.8. Corregir la altura inicial de la vista previa y comprobar que los controles quedan visibles en 730 × 480. Verificar por separado el arranque directo del ejecutable sin interfaz.
- [x] Simular un segundo monitor con una ventana nativa independiente de Godot al 100 % (1280 × 720), 125 % (1500 × 900), 150 % (1440 × 900) y 200 % (1600 × 900). Verificar dos mapas, zoom, proporciones, independencia de la mesa, pista pública, crónica privada, pausa negra y reanudación. Repetir con el paquete integrado en el ejecutable y comprobar entrada y salida de pantalla completa en el único monitor detectado.
- [x] Incluir **Jugadores → Chromecast · abrir en Chrome → Activar imagen y audio**. La pestaña recibe directamente el visor de jugadores y la mezcla pública estéreo de música, ambiente y efectos. Conexión local de solo lectura y acceso de un uso durante dos minutos. Sin captura del escritorio, el micrófono ni el sonido del sistema.
- [x] Comprobar imagen y señal de audio simultáneas en Edge (Chromium) con una copia instrumentada de la página del ejecutable. Verificar separación estéreo y límite de cola en `godot/tests/visor_cast.cjs`. Probar con `godot/tests/emision.gd` el rechazo de una clave inválida, pausa visual con música, exclusión de preescucha, convivencia con la mesa LAN y cierre al retirar el visor o iniciar otra partida.

## Validaciones físicas aplazadas

- [ ] Seguir la [guía de prueba física](PRUEBA_LAN.md). Probar una sesión simultánea en distintos equipos físicos de la misma LAN, incluido un corte de red y la reconexión. Comparar el desfase audible entre dispositivos, la estabilidad de los fundidos y los efectos durante los cambios de escena. Verificar la privacidad del chat y los cambios de permisos en esa sesión.
- [ ] Validar en Google Chrome con un Chromecast físico la fluidez, el desfase entre imagen y audio, los fundidos, la pausa y el cierre. Revisar la vista previa, [enviar únicamente la pestaña](https://support.google.com/chromecast/answer/3228332?hl=es) con sonido, detener el envío desde Chrome y desconectar con Esc.
- [ ] Dirigir una sesión completa con el visor en un segundo monitor físico y escalados distintos.
