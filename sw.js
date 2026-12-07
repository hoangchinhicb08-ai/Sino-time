// SinoTime service worker: mở được app khi mất mạng.
// Chỉ xử lý tệp của chính app (cùng tên miền), luôn lấy bản mới từ mạng trước, mất mạng mới dùng bản đã lưu.
// Dữ liệu Supabase và thư viện ngoài không đi qua bộ nhớ đệm này.
const C='sinotime-v14';const FILES=['./','index.html','manifest.webmanifest','icon-512.png','icon-180.png','logo.png','hdbizflow.svg','hdbizflow-white.svg','fonts/HDFlow-Sans-400-Stable.woff2','fonts/HDFlow-Sans-500-Stable.woff2','fonts/HDFlow-Sans-600-Stable.woff2','fonts/HDFlow-Sans-700-Stable.woff2','fonts/HDFlow-Sans-800-Stable.woff2'];
self.addEventListener('install',e=>{e.waitUntil(caches.open(C).then(c=>c.addAll(FILES)));self.skipWaiting()});
self.addEventListener('activate',e=>{e.waitUntil(caches.keys().then(k=>Promise.all(k.filter(x=>x!==C).map(x=>caches.delete(x)))));self.clients.claim()});
self.addEventListener('fetch',e=>{const u=new URL(e.request.url);if(e.request.method!=='GET'||u.origin!==location.origin)return;
  e.respondWith(fetch(e.request).then(res=>{if(res.ok){const cp=res.clone();caches.open(C).then(c=>c.put(e.request,cp))}return res})
    .catch(()=>caches.match(e.request,{ignoreSearch:true}).then(r=>r||caches.match('index.html'))))});
