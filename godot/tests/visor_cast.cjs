// Verificar la página sin receptor físico. Simular Web Audio y WebSocket.
const assert=require('node:assert/strict')
const html=require('node:fs').readFileSync(require('node:path').join(__dirname,'../visor.html'),'utf8')
const script=html.split('<script>')[1].split('</script>')[0].replace('ACCESO_LOCAL','12345-prueba')
const acciones=[],sonidos=[]
const dibujo={drawImage:()=>acciones.push('foto'),clearRect:()=>acciones.push('negro')}
const elementos={canvas:{hidden:true,getContext:()=>dibujo},'#inicio':{},'#aviso':{},'#fin':{}}
let ws,contexto
class AudioContext{
  constructor(){contexto=this; this.currentTime=1}
  async resume(){}
  close(){this.cerrado=true}
  createBuffer(canales,n,hz){
    assert.equal(canales,2)
    assert.equal(hz,48000)
    const datos=[new Float32Array(n),new Float32Array(n)]
    return {getChannelData:i=>datos[i]}
  }
  createBufferSource(){return {connect(){},start(t){sonidos.push([t,this.buffer])}}}
}
class WebSocket{
  constructor(url){ws=this;assert.equal(url,'ws://127.0.0.1:12345/')}
  send(clave){assert.equal(clave,'prueba')}
  close(){this.cerrado=true}
}
const document={querySelector:k=>elementos[k]}
const window={addEventListener(){}}
const createImageBitmap=async()=>({width:960,height:600,close(){}})
require('node:vm').runInNewContext(script,{document,window,WebSocket,AudioContext,createImageBitmap,Blob})
async function probar(){
  await elementos['#inicio'].onclick()
  ws.onopen()
  await ws.onmessage({data:new ArrayBuffer(8)})
  assert.equal(elementos.canvas.hidden,false)
  const data=new ArrayBuffer(16+1920*4)
  const pcm=new DataView(data)
  pcm.setUint32(0,0x31445541,true)
  pcm.setUint32(4,48000,true)
  pcm.setInt16(16,16384,true)
  pcm.setInt16(18,-8192,true)
  await ws.onmessage({data})
  await ws.onmessage({data:'pausa'})
  await ws.onmessage({data:data.slice(0,16)})
  await ws.onmessage({data})
  assert.deepEqual(acciones,['foto','negro'])
  assert.equal(sonidos[0][1].getChannelData(0)[0],.5)
  assert.equal(sonidos[0][1].getChannelData(1)[0],-.25)
  assert.ok(Math.abs(sonidos[1][0]-sonidos[0][0]-.08)<.0001)
  for(let i=0;i<30;i++) await ws.onmessage({data})
  assert.ok(sonidos.at(-1)[0]<=1.24)
  ws.onclose()
  assert.ok(ws.cerrado && contexto.cerrado && elementos.canvas.hidden)
  console.log('CAST ESTEREO OK')
}
probar().catch(e=>{console.error(e);process.exitCode=1})
