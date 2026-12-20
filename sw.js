/* Backstage Service Worker. Version wird beim Build gesetzt. */
const V='backstage-fix-login-1220';
const CORE=['./','./index.html','./bericht.html','./manifest.json','./icon-192.png','./icon-512.png'];
const EXT=['cdn.jsdelivr.net','fonts.googleapis.com','fonts.gstatic.com'];
self.addEventListener('install',e=>{e.waitUntil(caches.open(V).then(c=>c.addAll(CORE.map(u=>new Request(u,{cache:'reload'})))).then(()=>self.skipWaiting()))});
self.addEventListener('activate',e=>{e.waitUntil(caches.keys().then(ks=>Promise.all(ks.filter(k=>k!==V).map(k=>caches.delete(k)))).then(()=>self.clients.claim()))});
self.addEventListener('fetch',e=>{const r=e.request;if(r.method!=='GET')return;const u=new URL(r.url);
 if(u.origin===location.origin){
  /* Seiten: immer zuerst aus dem Netz (neuester Stand), offline aus dem Speicher */
  if(r.mode==='navigate'||/\.(html|json)$/.test(u.pathname)||u.pathname.endsWith('/')){
   e.respondWith(fetch(r,{cache:'no-store'}).then(res=>{if(res.ok){const c=res.clone();caches.open(V).then(x=>x.put(r,c))}return res}).catch(()=>caches.match(r,{ignoreSearch:true}).then(m=>m||caches.match('./index.html'))));return}
  e.respondWith(caches.match(r).then(m=>m||fetch(r).then(res=>{if(res.ok){const c=res.clone();caches.open(V).then(x=>x.put(r,c))}return res})));return}
 if(EXT.includes(u.hostname)){
  /* Bibliothek und Schriften: aus dem Speicher, im Hintergrund auffrischen */
  e.respondWith(caches.open(V).then(c=>c.match(r).then(m=>{const f=fetch(r).then(res=>{if(res&&(res.ok||res.type==='opaque'))c.put(r,res.clone());return res}).catch(()=>m);return m||f})))}
 /* alles andere (Supabase-Login und Daten) geht direkt ins Netz */
});
