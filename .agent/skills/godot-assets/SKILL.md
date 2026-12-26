---
name: godot-assets
description: Integrar sprites, atlas, modelos glTF, texturas, fuentes y audio en proyectos Godot.
---

# Godot · Arte e importación

1. Inventariá fuentes, permisos de uso y atribuciones. Conservá originales editables fuera del contenido exportado cuando corresponda. Elegí compresión y filtrado según arte y plataforma.
2. Para atlas revisá márgenes, separación y sangrado con mipmaps. En modelos verificá escala, orientación, materiales y clips. Aplicá cambios mediante escena heredada o envolvente para que sobrevivan a reimportación.
3. Usá ResourceLoader para recursos importados. Para archivos leídos con FileAccess verificá filtros de exportación y rutas con mayúsculas exactas. Conservá .import y .uid de origen y evitá editar derivados en .godot.
4. Reimportá en una copia limpia y abrí la escena exportada. Compará encuadre, transparencia, color y duración con la fuente.
