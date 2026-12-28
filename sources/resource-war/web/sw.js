// Resource War : garde les fichiers du jeu dans l'appareil pour jouer sans internet. Fabriqué par web.py.
const L=/*LISTE*/{}; // chemin : [empreinte, taille, 1 = code]
const C='resource-war',B=new URL('./',self.location).href;
const cle=p=>B+p+'?h='+L[p][0];
const hex=async b=>[...new Uint8Array(await crypto.subtle.digest('SHA-256',b))].slice(0,6).map(v=>v.toString(16).padStart(2,'0')).join('');
// le fichier n'est gardé que s'il correspond exactement à cette version du jeu
async function prend(p,mode){const r=await fetch(B+p,{cache:mode||'no-cache'});if(!r.ok)return{r};const b=await r.arrayBuffer(),n=new Response(b,{headers:{'Content-Type':r.headers.get('Content-Type')||'application/octet-stream'}}),ok=await hex(b)==L[p][0];return{r:n,ok}}
async function garde(p,r){try{await(await caches.open(C)).put(cle(p),r)}catch(e){console.warn('place insuffisante',p,e)}}
self.addEventListener('install',e=>e.waitUntil((async()=>{const c=await caches.open(C);
 await Promise.all(Object.keys(L).filter(p=>L[p][2]).map(async p=>{if(await c.match(cle(p)))return;const x=await prend(p,'reload');if(!x.ok)throw Error('version incomplète : '+p);await c.put(cle(p),x.r)}))})()));
self.addEventListener('activate',e=>e.waitUntil((async()=>{const c=await caches.open(C),bon=new Set(Object.keys(L).map(cle));for(const k of await c.keys())if(!bon.has(k.url))await c.delete(k);await self.clients.claim()})()));
self.addEventListener('fetch',e=>{const q=e.request;if(q.method!='GET'||!q.url.startsWith(B))return;let p=decodeURIComponent(new URL(q.url).pathname.slice(new URL(B).pathname.length))||'index.html';if(!L[p])return;
 e.respondWith((async()=>{const h=await(await caches.open(C)).match(cle(p));if(h)return h;const x=await prend(p);if(x.ok)e.waitUntil(garde(p,x.r.clone()));return x.r})())});
self.addEventListener('message',e=>{if(e.data?.t=='applique')return self.skipWaiting();
 if(e.data?.t=='etat')e.waitUntil((async()=>{const la=new Set((await(await caches.open(C)).keys()).map(k=>k.url)),m=[];let reste=0;for(const p in L){if(e.data.leger&&p.startsWith('assets/uhd/'))continue;if(!la.has(cle(p))){m.push([p,L[p][1]]);reste+=L[p][1]}}e.ports[0].postMessage({manque:m,reste})})())});
