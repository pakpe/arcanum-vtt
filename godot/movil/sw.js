const CACHE='arcanum-movil-v1'
const ARCHIVOS=['./','./index.html','./movil.css','./movil.js','./manifest.json','./icon-192.png','./icon-512.png']
self.addEventListener('install',e=>e.waitUntil(caches.open(CACHE).then(c=>c.addAll(ARCHIVOS))))
self.addEventListener('activate',e=>e.waitUntil(caches.keys().then(keys=>Promise.all(keys.filter(k=>k.startsWith('arcanum-movil-')&&k!==CACHE).map(k=>caches.delete(k))))))
self.addEventListener('fetch',e=>{
  if(e.request.method!=='GET') return
  const url=new URL(e.request.url)
  if(url.origin!==self.location.origin || !ARCHIVOS.some(p=>new URL(p,self.registration.scope).href===url.href)) return
  e.respondWith(fetch(e.request).catch(()=>caches.match(e.request)))
})
