extends RefCounted

# Una textura animada por efecto, compartida entre objetos y visores.
var fuentes := {}
var activos := {}
var tiempo := 0.0
var paso := 0.0

func preparar(m: Control,tipos: Dictionary) -> void:
	activos = tipos
	for tipo in activos:
		if fuentes.has(tipo): continue
		var vista := SubViewport.new()
		vista.size = Vector2i(384,384)
		vista.transparent_bg = true
		vista.disable_3d = true
		vista.gui_disable_input = true
		vista.render_target_update_mode = SubViewport.UPDATE_ONCE
		var capa := ColorRect.new()
		capa.size = vista.size
		var mat := ShaderMaterial.new()
		mat.shader = preload("res://ambiente.gdshader")
		mat.set_shader_parameter("tipo",tipo)
		capa.material = mat
		vista.add_child(capa)
		m.add_child(vista)
		fuentes[tipo] = vista

func avanzar(delta: float) -> bool:
	if activos.is_empty(): return false
	paso += delta
	if paso<1.0/30: return false
	tiempo += paso
	paso = 0
	for tipo in activos:
		var vista: SubViewport = fuentes[tipo]
		vista.get_child(0).material.set_shader_parameter("reloj",tiempo)
		vista.render_target_update_mode = SubViewport.UPDATE_ONCE
	return true

func textura(tipo: int) -> Texture2D:
	return fuentes[tipo].get_texture() if fuentes.has(tipo) else null