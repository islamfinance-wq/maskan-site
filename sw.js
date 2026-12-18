// Service worker: يخلّي التطبيق يفتح حتى من غير نت بعد أول زيارة
const V='maskan-v2';
const FILES=["./","./index.html","./manifest.webmanifest","./icons/icon-192.png","./icons/icon-512.png",  "./img/1479839672679-a46483c0e7c8.jpg",  "./img/1512917774080-9991f1c4c750.jpg",  "./img/1545324418-cc1a3fa10c00.jpg",  "./img/1580216643062-cf460548a66a.jpg",  "./img/1580587771525-78b9dba3b914.jpg",  "./img/1582268611958-ebfd161ef9cf.jpg",  "./img/1599809563132-4b678fb6f611.jpg",  "./img/1600596542815-ffad4c1539a9.jpg",  "./img/1613490493576-7fde63acd811.jpg",  "./img/1624204386084-dd8c05e32226.jpg"];
self.addEventListener('install',e=>{e.waitUntil(caches.open(V).then(c=>c.addAll(FILES)));self.skipWaiting()});
self.addEventListener('activate',e=>{e.waitUntil(caches.keys().then(ks=>Promise.all(ks.filter(k=>k!==V).map(k=>caches.delete(k)))));self.clients.claim()});
self.addEventListener('fetch',e=>{
  if(e.request.method!=='GET')return;
  const u=new URL(e.request.url);
  if(u.origin!==location.origin)return; // الخطوط من جوجل تمشي عادي
  if(e.request.mode==='navigate'){ // الصفحة: جيب الجديد من النت، ولو مفيش نت استخدم المحفوظ
    e.respondWith(fetch(e.request).then(r=>{const c=r.clone();caches.open(V).then(x=>x.put('./index.html',c));return r}).catch(()=>caches.match('./index.html')));return}
  e.respondWith(caches.match(e.request).then(r=>r||fetch(e.request)));
});
