---
name: godot-architecture
description: Organizar escenas, señales, recursos y código GDScript o C# en Godot y corregir dependencias entre nodos.
---

# Godot · Escenas y programación

1. Trazá quién instancia, conecta, modifica y libera cada nodo. Encapsulá cada escena para poder probarla aislada. Pasá dependencias antes de add_child si _ready las necesita. Los hijos reciben _ready antes que su padre.
2. Separá configuración Resource compartida del estado mutable de cada instancia. Probá dos instancias con valores distintos. Revisá subrecursos compartidos y resource_local_to_scene si hay contaminación.
3. Conectá señales una vez por ciclo de vida. Tras await comprobá validez y pertenencia al árbol si pudo cambiar la escena. Reservá autoload para servicios que realmente sobreviven al cambio.
4. En C# distinguí referencias administradas de objetos nativos vivos. Revisá suscripciones externas al salir del árbol. Reabrí la escena y verificá que cada evento tenga un único efecto.
