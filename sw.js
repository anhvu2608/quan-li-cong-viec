// Service worker: giúp app cài được và mở nhanh. Dữ liệu (Supabase) không bao giờ bị lưu lại ở đây.
const VER = 'koc-v19';
const SHELL = ['./', 'index.html', 'config.js', 'manifest.webmanifest', 'icons/icon-192.png', 'icons/icon-512.png'];

self.addEventListener('install', e => {
  e.waitUntil(
    caches.open(VER)
      .then(c => c.addAll(SHELL.map(u => new Request(u, { cache: 'reload' }))))
      .then(() => self.skipWaiting())
  );
});

self.addEventListener('activate', e => {
  e.waitUntil(
    caches.keys()
      .then(ks => Promise.all(ks.filter(k => k !== VER).map(k => caches.delete(k))))
      .then(() => self.clients.claim())
  );
});

self.addEventListener('fetch', e => {
  const r = e.request;
  if (r.method !== 'GET') return;
  const u = new URL(r.url);
  if (u.hostname.endsWith('supabase.co')) return; // dữ liệu và đăng nhập luôn đi thẳng lên mạng

  if (u.origin === location.origin) {
    // File của app: ưu tiên bản mới nhất từ mạng, mất mạng thì dùng bản đã lưu
    // 'no-cache': luôn hỏi lại máy chủ, vì GitHub Pages cho trình duyệt giữ bản cũ tới 10 phút.
    // Phải gọi bằng r.url: với fetch(r, ...) lúc mở trang, Chrome vẫn lấy bản lưu tạm
    e.respondWith(
      fetch(r.url, { cache: 'no-cache' }).then(res => {
        if (res.ok) { const cp = res.clone(); caches.open(VER).then(c => c.put(r, cp)); }
        return res;
      }).catch(() =>
        caches.match(r, { ignoreSearch: true }).then(m =>
          m || (r.mode === 'navigate' ? caches.match('index.html') : Response.error())
        )
      )
    );
    return;
  }

  if (u.hostname === 'cdn.jsdelivr.net' || u.hostname === 'cdnjs.cloudflare.com') {
    // Thư viện (Supabase, ExcelJS): dùng bản đã lưu cho nhanh, đồng thời cập nhật ngầm
    e.respondWith(
      caches.match(r).then(m => {
        const f = fetch(r).then(res => {
          if (res.ok || res.type === 'opaque') { const cp = res.clone(); caches.open(VER).then(c => c.put(r, cp)); }
          return res;
        }).catch(() => m);
        return m || f;
      })
    );
  }
});
