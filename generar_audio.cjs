// Generador reproducible de los sonidos incluidos en Arcanum. Ejecutar con Node.
const fs = require("node:fs")
const path = require("node:path")
const dir = path.join(__dirname,"godot","assets","audio")
fs.mkdirSync(dir,{recursive:true})
const rate = 32000, tau = 2*Math.PI, sin = Math.sin, exp = Math.exp
let seed = 31594
function random() {
  seed = (Math.imul(seed,1664525)+1013904223)>>>0
  return seed/4294967296
}
function pista(nombre,segundos,continua,crear) {
  if(process.argv.includes("--dados") && !nombre.startsWith("tirada_")) return
  const N = segundos*rate
  const L = new Float32Array(N), R = new Float32Array(N)
  function voz(inicio,duracion,pan,onda) {
    const pos = Math.round(inicio*rate)
    const izq = Math.sqrt((1-pan)/2), der = Math.sqrt((1+pan)/2)
    for (let j=0;j<duracion*rate;j++) {
      if (!continua && pos+j>=N) break
      const n = (pos+j)%N
      const sample = onda(j/rate,j)
      L[n] += izq*sample
      R[n] += der*sample
    }
  }
  function sala(cantidad) {
    const original = [L.slice(),R.slice()]
    for (const [c,canal] of [L,R].entries()) {
      for(let i=0;i<31;i++){
        const d=.029+.004*i+.0018*i*i+random()*.018
        const muestras=Math.round(d*rate)
        const gain=cantidad*(random()>.5?1:-1)*exp(-2.1*d)
        const fuente=original[(c+i)%2]
        for(let j=continua?0:muestras;j<N;j++) canal[j]+=gain*fuente[(j+N-muestras)%N]
      }
    }
  }
  crear(voz,sala)
  const bytes = Buffer.alloc(44+N*4)
  bytes.write("RIFF"); bytes.writeUInt32LE(36+N*4,4); bytes.write("WAVEfmt ",8)
  bytes.writeUInt32LE(16,16); bytes.writeUInt16LE(1,20); bytes.writeUInt16LE(2,22)
  bytes.writeUInt32LE(rate,24); bytes.writeUInt32LE(rate*4,28); bytes.writeUInt16LE(4,32)
  bytes.writeUInt16LE(16,34); bytes.write("data",36); bytes.writeUInt32LE(N*4,40)
  let pico=0
  for(const canal of [L,R]) for(const x of canal) pico=Math.max(pico,Math.abs(x))
  for(const [i,canal] of [L,R].entries()) {
    for(let j=0;j<N;j++){
      let y=canal[j]
      // Cosido de la onda de ruido en los extremos del bucle.
      if(continua && j<320) y+=(canal[N-1]-canal[0])*(1-j/320)**3
      if(!continua) y*=Math.min(1,(N-j)/6400,j/128)
      bytes.writeInt16LE(Math.round(22600*Math.tanh(y/pico)),44+4*j+2*i)
    }
  }
  fs.writeFileSync(path.join(dir,nombre+".wav"),bytes)
}
const hz = midi=>440*2**((midi-69)/12)
pista("senderos",40,true,(voz,sala)=>{
  const acordes=[[38,45,53,60,64],[34,41,50,57,62],[41,48,55,57,60],[36,43,52,55,62],
    [38,45,53,57,64],[31,43,50,58,65],[34,41,53,57,62],[33,45,52,55,62]]
  for(const [i,acorde] of acordes.entries()){
    for(const [k,nota] of acorde.entries()){
      for (let lado of [-1,1]){
        const f=tau*hz(nota)*(1+lado*.0014)
        voz(i*5+.027*k,8,lado*.6,t=>{
          const a=f*t+.12*sin(3.3*t+k)
          return (.11-.012*k)*sin(Math.PI*t/8)**2*(sin(a)+.23*sin(2*a)+.12*sin(3*a))
        })
      }
    }
    for(const [j,k] of [1,2,4,3,2,3,4,2].entries()){
      if((j+i)%5===3) continue
      const f=tau*hz(acorde[k]+(j%3===2?12:0))
      voz(i*5+j*.625+random()*.025,4,(k-3)*.25,t=>
        .22*(1-exp(-140*t))*exp(-1.85*t)*(sin(f*t)+.36*exp(-4*t)*sin(2.002*f*t)+.18*exp(-7*t)*sin(3.01*f*t)))
    }
  }
  sala(.13)
})
function ruido(f) {
  let valor=0
  const a=1-exp(-tau*f/rate)
  return ()=>valor+=a*(2*random()-1-valor)
}
pista("lluvia",18,true,(voz,sala)=>{
  for(const lado of [-.78,0,.78]){
    const agua=ruido(4900),grave=ruido(340),viento=ruido(65)
    voz(0,18,lado,t=>(.82+.13*sin(tau*t/9+lado))*((agua()*.18+grave()*.32)+viento()*.61))
  }
  for(let i=0;i<1150;i++){
    const f=(700+random()*2650)*tau, gain=.025+.18*random()**3
    voz(random()*18,.12,random()*2-1,t=>gain*exp(-51*t)*(1-exp(-1200*t))*(sin(f*t*(1+4.3*t))+.7*(random()-.5)))
  }
})
pista("noche",20,true,(voz,sala)=>{
  for(const lado of [-.65,.65]){
    const aire=ruido(650),brisa=ruido(90)
    voz(0,20,lado,t=>(aire()*.08+brisa()*.37)*(.65+.3*sin(tau*t/10+lado)))
  }
  for(let i=0;i<46;i++){
    const f=(3100+random()*1250)*tau, pos=random()*20,pan=random()*1.8-.9
    for(let j=0;j<4;j++) voz(pos+.094*j,.072,pan,t=>.023*sin(Math.PI*t/.072)**2*sin(f*t+.24*sin(t*213)))
  }
  for(let i of [2,12]) for(let j of [0,1]) voz(i+j*.66,.61,.45,t=>
    .074*sin(Math.PI*t/.61)**2*sin(tau*(405-36*j)*t+1.5*sin(12*t)))
  sala(.09)
})
pista("campana",5,false,(voz,sala)=>{
  for(const [i,r] of [1,1.996,2.71,4.08,5.38,6.82].entries())
    voz(0,5,(random()-.5)*.6,t=>sin(tau*392*r*t)*exp(-(.95+i*.53)*t)/(1+i*.42))
  sala(.16)
})
pista("trueno",7,false,(voz,sala)=>{
  for(let i=0;i<26;i++){
    const graves=ruido(65+random()*90),golpe=ruido(1900)
    const pos=i===0?.05:random()**2*3.7+.09
    voz(pos,3.2,random()*1.5-.75,t=>(graves()+golpe()*.34*exp(-20*t))*exp(-1.85*t-pos*.55)*(1-exp(-360*t)))
  }
  sala(.17)
})
// Dados sobre madera. Los golpes principales coinciden con los arcos de dado.gd.
seed = 73154
for(const cantidad of [1,4]){
  pista(cantidad===1?"tirada_dado":"tirada_grupo",cantidad===1?1.49:1.67,false,(voz,sala)=>{
    for(let i=0;i<cantidad;i++){
      const retraso=i*.052, tono=.95+random()*.13, pan=cantidad===1?0:(i-1.5)*.28
      function golpe(inicio,nivel){
        const seco=ruido(5900), cuerpo=ruido(1150), f=tono*(.92+random()*.16)
        voz(inicio+retraso,.115,pan+.18*inicio-.16,t=>{
          const chasquido=(seco()*.85+sin(tau*2310*f*t)*.26)*exp(-395*t)
          const madera=(cuerpo()*.52+sin(tau*327*f*t)*.31+sin(tau*586*f*t)*.20)*exp(-79*t)
          return nivel*(chasquido+madera+sin(tau*158*t)*.13*exp(-48*t))
        })
      }
      for(const [t,g] of [[.012,.58],[.055,.35],[.108,.46],[.19,.29],[.32,.17],[.46,.12],[.61,.15],
        [.52*1.42,1],[.792,.27],[.92,.17],[1.08,.13],[.83*1.42,.65],[1.245,.30],[1.31,.27],[1.36,.22],[1.405,.32]])
        golpe(t,g)
      const roce=ruido(1400)
      voz(retraso,1.42,pan,t=>roce()*.067*(.7+.3*sin(tau*(24-7*t)*t))*exp(-1.2*t))
    }
    sala(.042)
  })
}
