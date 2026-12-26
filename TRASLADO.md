# Trasladar una campaña de Arcanum

## En el equipo de origen

1. Guardá la partida y comprobá que aparece en **Partida**. Repetí esto para cada partida que quieras conservar.
2. En **Biblioteca**, elegí la historia. Si hay archivos faltantes, usá **Volver a vincular** y seleccioná el recurso correspondiente. Si renombraste el mapa en el disco, elegí el archivo con su nombre nuevo y la misma extensión. Arcanum copia el recurso donde la historia lo espera.
3. Activá **Incluir partidas en ZIP** antes de pulsar **Exportar ZIP**. Sin esa opción, el paquete solo lleva recursos. Guardá el ZIP fuera de la biblioteca. Volvé a activar la opción si repetís la exportación.
4. Conservá el original y una copia del ZIP. El paquete puede contener crónicas privadas del máster. Trasladalo únicamente a un destino de confianza.

## En la instalación de destino

1. Abrí Arcanum.exe y entrá en **Biblioteca → Importar ZIP**. Elegí el archivo.
2. En la vista previa, verificá los recursos y la cantidad de partidas. Si faltan partidas, cancelá y repetí la exportación con la casilla activada. Si ya existe la historia, usá la copia numerada o elegí otro nombre libre.
3. Pulsá **Importar historia**. Elegí la historia importada y retomá la partida desde **Partida**.
4. Comprobá mapa, fichas, puntos de golpe, notas, ilustraciones y mezcla de audio. Guardá en un espacio nuevo, cerrá la aplicación y volvé a abrir ambas partidas sin acceder al ZIP.

La simulación automatizada se ejecuta con ProbarTraslado.ps1 desde el proyecto, con Godot 4.8 y el ejecutable ya compilado. Usa datos ficticios en dos perfiles temporales dentro de build.
