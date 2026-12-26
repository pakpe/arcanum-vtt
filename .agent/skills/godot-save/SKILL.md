---
name: godot-save
description: Implementar perfiles, guardado, configuración y migraciones de datos en Godot.
---

# Godot · Partidas y persistencia

1. Guardá en user:// salvo requisito portable explícito. Separá preferencias, progreso permanente y sesión. Serializá IDs y valores con versión de esquema. Convertí vectores y enums de forma explícita si usás JSON.
2. Escribí un temporal en el mismo directorio, cerralo y validá su lectura antes de rotar la copia anterior. Comprobá códigos de error y restaurá el respaldo si falla el reemplazo. Conservá archivos de versiones desconocidas.
3. Migrá sobre una copia con pasos por versión y validá rangos, referencias y tipos. Para datos externos evitá deserializar objetos ejecutables. Reconstruí entidades antes de enlazarlas.
4. Probá ida y vuelta, archivo truncado, formato anterior, carpeta sin escritura y cierre durante guardado con perfiles descartables.
