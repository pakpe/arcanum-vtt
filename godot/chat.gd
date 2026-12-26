extends RefCounted

# El historial pertenece a la conexión, nunca a la campaña.
const LIMITE = 400
var historial := []
var permisos := {}
var escritura := false
var disponible := false
var aviso := ""
signal cambio
signal mensaje

static func valido(texto: Variant) -> bool:
	if not texto is String or texto.length()>LIMITE or texto.strip_edges()=="": return false
	for i in texto.length():
		var n: int = texto.unicode_at(i)
		if n<32 or (n>=127 and n<=159) or (n>=0x2028 and n<=0x202e) or (n>=0x2066 and n<=0x2069): return false
	return true

func limpiar() -> void:
	historial.clear()
	permisos.clear()
	escritura = false
	disponible = false
	aviso = ""
	cambio.emit()

func iniciar(permitido: bool) -> void:
	disponible = true
	escritura = permitido
	cambio.emit()

func registrar(d: Dictionary) -> void:
	historial.append(d)
	if historial.size()>100: historial.pop_front()
	mensaje.emit()

func permitir(red,id: String,valor: bool) -> void:
	if not red.servidor.is_listening(): return
	for c in red.conexiones:
		if c.id==id and id!="":
			if c.ws.send_text(JSON.stringify({"escritura":valor}))==OK:
				permisos[id] = valor
				c.escritura = valor
				cambio.emit()
			return

func enviar(red,texto: String,destino: String) -> bool:
	aviso = ""
	if not disponible or not escritura or not valido(texto): return false
	texto = texto.strip_edges()
	if red.servidor.is_listening():
		if destino!="" and not red.conexiones.any(func(c): return c.id==destino):
			aviso = "El destinatario se desconectó."
			return false
		return distribuir(red,"",texto,destino)
	if destino not in ["","master"] or red.cliente==null or red.sesion=="": return false
	var orden := [red.sesion,red.secuencia+1,"chat",{"texto":texto,"destino":destino}]
	if red.cliente.send_text(JSON.stringify(orden))!=OK: return false
	red.secuencia += 1
	return true

func aceptar(red,c: Dictionary,d: Variant,ahora: int) -> bool:
	var motivo := ""
	if not c.escritura: motivo = "El máster dejó el chat en modo lectura."
	elif not d is Dictionary or d.size()!=2 or not valido(d.get("texto")) or d.get("destino") not in ["","master"]:
		motivo = "Mensaje o destino inválido."
	elif ahora-c.ultimo_chat<500: motivo = "Esperá un instante antes de volver a enviar."
	if motivo!="": return c.ws.send_text(JSON.stringify({"error_chat":motivo}))==OK
	c.ultimo_chat = ahora
	return distribuir(red,c.id,d.texto.strip_edges(),d.destino)

func distribuir(red,autor: String,texto: String,destino: String) -> bool:
	var grupo: Dictionary = red.m.permisos.grupo()
	if autor!="" and not grupo.has(autor): return false
	if autor=="" and destino!="" and not grupo.has(destino): return false
	var persona: Dictionary = grupo.get(autor,{"nombre":"Máster","rol":"máster"})
	var d := {"nombre":persona.nombre,"rol":persona.rol,"texto":texto,"privado":destino!=""}
	var paquete := JSON.stringify({"chat":d})
	for c in red.conexiones:
		if c.id=="" or not grupo.has(c.id): continue
		if destino!="" and c.id!=autor and c.id!=destino: continue
		if c.ws.send_text(paquete)!=OK and destino!="":
			aviso = "No se pudo entregar el mensaje privado."
			return false
	if autor=="" and destino!="": d.para = grupo[destino].nombre
	registrar(d)
	return true

func recibir(d: Dictionary) -> void:
	if d.get("escritura") is bool:
		escritura = d.escritura
		aviso = ""
		cambio.emit()
	elif d.get("error_chat") is String:
		aviso = d.error_chat.left(100)
		cambio.emit()
	elif d.get("chat") is Dictionary:
		var entrada = d.chat
		if entrada.size()!=4 or not valido(entrada.get("texto")) or not valido(entrada.get("nombre")): return
		if entrada.get("rol") not in ["jugador","observador","máster"] or not entrada.get("privado") is bool: return
		registrar(entrada)
