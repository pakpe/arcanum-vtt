---
name: godot-export
description: Generar y verificar builds Godot de escritorio, web y móviles con presets y plantillas.
---

# Godot · Exportación y distribución

1. Confirmá motor, plantillas coincidentes, backend y plataformas pedidas. Revisá export_presets.cfg y recursos cargados dinámicamente. Generá fuera de res:// para evitar incluir paquetes previos.
2. Ejecutá godot --headless --path PROYECTO --export-release "PRESET" RUTA_ABSOLUTA usando el nombre real y directorio creado. Revisá registro y salida. Conservá PCK y bibliotecas junto al binario si son externos.
3. Para web serví por HTTP y verificá cabeceras requeridas por el modo de hilos. En móvil comprobá SDK, orientación, permisos, área segura y firma disponible. Excluí claves, perfiles y credenciales del paquete.
4. Probá desde una extracción limpia en el destino disponible, incluyendo carga de recursos y escritura de perfil. Distinguí exportación exitosa de prueba en dispositivo. Publicar en tiendas requiere un pedido específico.
