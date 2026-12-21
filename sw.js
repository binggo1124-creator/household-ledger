/* 우리 가족 가계부 — 앱 화면 저장(빠른 실행·오프라인 열기)
   - 앱 화면 파일은 "인터넷 먼저(브라우저 기억 무시), 안 되면 저장본" 방식이라 고친 내용이 바로 반영됩니다.
   - 가계부 데이터(Supabase 서버 통신)는 저장하지 않고 항상 서버와 직접 주고받습니다. */
const CACHE = 'family-ledger-v2';
const SHELL = ['./', './index.html', './version.json', './config.js', './vendor/supabase.js', './manifest.webmanifest',
  './icons/icon-192.png', './icons/icon-512.png', './icons/apple-touch-icon.png', './icons/favicon-32.png'];
self.addEventListener('install', e => { e.waitUntil(caches.open(CACHE).then(c => c.addAll(SHELL)).then(() => self.skipWaiting())); });
self.addEventListener('activate', e => { e.waitUntil(caches.keys().then(ks => Promise.all(ks.filter(k => k !== CACHE).map(k => caches.delete(k)))).then(() => self.clients.claim())); });
self.addEventListener('fetch', e => {
  const req = e.request; const url = new URL(req.url);
  if (req.method !== 'GET' || url.origin !== self.location.origin) return;   // 서버 통신은 건드리지 않음
  e.respondWith(fetch(req, {cache: 'no-cache'}).then(res => { if (res.ok) { const copy = res.clone(); caches.open(CACHE).then(c => c.put(req, copy)); } return res; })
    .catch(() => caches.match(req).then(r => r || caches.match('./index.html'))));
});
