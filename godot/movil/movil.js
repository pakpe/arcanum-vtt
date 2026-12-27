'use strict'
const $=id=>document.getElementById(id)
let socket=null,sesion='',secuencia=0,audio=null,siguiente=0,imagenUrl='',propias=[]
function estado(t){$('estado').textContent=t}
function desconectar(mensaje='Sin conexión'){
  const anterior=socket;socket=null;sesion='';secuencia=0;propias=[]
  if(anterior){anterior.onclose=null;anterior.close()}
  if(audio){audio.close();audio=null}
  if(imagenUrl){URL.revokeObjectURL(imagenUrl);imagenUrl=''}
  $('imagen').removeAttribute('src');$('mensajes').replaceChildren();$('texto').value='';$('clave').value=''
  $('mesa').hidden=true;$('conexion').hidden=false;estado(mensaje)
}
function enviar(tipo,valor){if(!socket||socket.readyState!==WebSocket.OPEN||!sesion)return;socket.send(JSON.stringify([sesion,++secuencia,tipo,valor]))}
function sonido(datos){
  if(!audio||datos.byteLength<16)return
  const hz=datos.getUint32(4,true),n=Math.round(hz*.04)
  if(hz<8000||hz>192000||(datos.byteLength!==16&&datos.byteLength!==16+n*4))return
  const ahora=audio.currentTime;if(siguiente<ahora)siguiente=ahora+.06;if(siguiente>ahora+.24)return
  if(datos.byteLength>16){const buffer=audio.createBuffer(2,n,hz);for(let c=0;c<2;c++){const salida=buffer.getChannelData(c);for(let i=0;i<n;i++)salida[i]=datos.getInt16(16+i*4+c*2,true)/32768}const fuente=audio.createBufferSource();fuente.buffer=buffer;const volumen=audio.createGain();volumen.gain.value=Number($('volumen').value)/100;fuente.connect(volumen);volumen.connect(audio.destination);fuente.start(siguiente)}
  siguiente+=n/hz
}
function mensaje(d){const p=document.createElement('p');p.textContent=`${d.nombre}${d.privado?' · privado':''}: ${d.texto}`;$('mensajes').append(p);while($('mensajes').children.length>100)$('mensajes').firstChild.remove()}
function vista(d){
  $('pausa').hidden=d.modo!=='pausa';$('imagen').hidden=d.modo==='pausa';$('publicacion').textContent=typeof d.texto==='string'?d.texto:''
  const previa=$('fichas').value;propias=Array.isArray(d.propias)?d.propias:[];$('fichas').replaceChildren()
  for(const f of propias){const o=document.createElement('option');o.value=f.id;o.textContent=`${f.nombre} · ${f.pg} PG`;$('fichas').append(o)}
  if(propias.some(f=>f.id===previa))$('fichas').value=previa
  actualizarFlechas()
}
function actualizarFlechas(){const f=propias.find(x=>x.id===$('fichas').value);$('movimiento').hidden=!propias.length;document.querySelectorAll('[data-paso]').forEach(b=>b.disabled=!f||!f.mover)}
function recibir(e){
  if(typeof e.data==='string'){
    let d;try{d=JSON.parse(e.data)}catch{return}
    if(!sesion&&typeof d.sesion==='string'){sesion=d.sesion;estado('Conectado');$('conexion').hidden=true;$('mesa').hidden=false;$('texto').disabled=!d.escritura;if(d.audio===1)socket.send('AUD1');return}
    if(!sesion)return
    if(d.chat)mensaje(d.chat);else if(typeof d.escritura==='boolean')$('texto').disabled=!d.escritura;else if(d.error_chat)estado(d.error_chat);else if(d.modo)vista(d)
    return
  }
  if(!sesion||!(e.data instanceof ArrayBuffer))return
  const datos=new DataView(e.data)
  if(datos.byteLength>=4&&datos.getUint32(0,true)===0x31445541){sonido(datos);return}
  if(datos.byteLength>1048576)return
  const previa=imagenUrl;imagenUrl=URL.createObjectURL(new Blob([e.data],{type:'image/jpeg'}));$('imagen').src=imagenUrl;if(previa)URL.revokeObjectURL(previa)
}
$('conectar').onclick=async()=>{
  if(socket)return
  let url;try{url=new URL($('direccion').value);if(url.protocol!=='wss:')throw Error()}catch{estado('Ingresá una dirección segura wss://');return}
  const clave=$('clave').value.trim();if(!/^[a-f0-9]{64}$/.test(clave)){estado('Invitación inválida');return}
  try{audio=new AudioContext();await audio.resume();socket=new WebSocket(url.href);socket.binaryType='arraybuffer';socket.onopen=()=>socket.send(clave);socket.onmessage=recibir;socket.onclose=()=>desconectar('Conexión perdida o invitación rechazada');socket.onerror=()=>estado('No se pudo conectar');estado('Conectando…')}catch{desconectar('No se pudo conectar')}
}
$('salir').onclick=()=>desconectar()
$('fichas').onchange=actualizarFlechas
document.querySelectorAll('[data-paso]').forEach(b=>b.onclick=()=>enviar($('fichas').value,Number(b.dataset.paso)))
$('chat').onsubmit=e=>{e.preventDefault();const texto=$('texto').value.trim();if(texto){enviar('chat',{texto,destino:$('destino').value});$('texto').value=''}}
window.addEventListener('load',()=>{if('serviceWorker'in navigator)navigator.serviceWorker.register('./sw.js').catch(e=>console.warn('No se pudo registrar la aplicación',e))})
