# Todo Listesi API — Kısa Dokümantasyon

Bu dosya Express.js ile hazırlanmış küçük Todo API'sinin rotalarını ve örnek istekleri içerir.

Temel bilgiler
- Sunucu ana yolu: `http://localhost:3000`
- Korumalı rotalar JWT ile korunur. Header: `Authorization: Bearer <JWT>`
- JWT secret ve DB ayarları `/api/.env` ve `/api/dbConfig.js` içindedir.
- Auth middleware: `/api/middleware/auth.js`
- Servisler: `/api/authService.js`, `/api/todoService.js`

Rotlar ve örnekler

1) GET /
- Açıklama: Sağlık kontrolü (public)
- Örnek:
  GET /
- Yanıt: `"Todo Listesi API çalışıyor!"`

2) POST /api/auth/register
- Açıklama: Yeni kullanıcı kayıt
- Body: `{ "username": "alice", "password": "secret" }`
- Örnek curl:
  curl -X POST http://localhost:3000/api/auth/register \
   -H "Content-Type: application/json" \
   -d '{"username":"alice","password":"secret"}'
- Başarılı (201): `{ "message": "Kullanıcı başarıyla kaydedildi.", "token": "<JWT>", "userId": 123 }`

3) POST /api/auth/login
- Açıklama: Kullanıcı girişi
- Body: `{ "username": "alice", "password": "secret" }`
- Örnek curl:
  curl -X POST http://localhost:3000/api/auth/login \
   -H "Content-Type: application/json" \
   -d '{"username":"alice","password":"secret"}'
- Başarılı (200): `{ "message":"Giriş başarılı.","token":"<JWT>","userId":123 }`

4) GET /api/todos
- Açıklama: Kullanıcının tüm todolarını getirir (korumalı)
- Header: `Authorization: Bearer <JWT>`
- Örnek curl:
  curl -H "Authorization: Bearer <JWT>" http://localhost:3000/api/todos
- Başarılı (200): `[ { "id":1, "task":"Buy milk", "isCompleted":false }, ... ]`

5) POST /api/todos
- Açıklama: Yeni todo ekleme (korumalı)
- Body: `{ "task": "Yeni görev" }`
- Örnek curl:
  curl -X POST http://localhost:3000/api/todos \
   -H "Content-Type: application/json" \
   -H "Authorization: Bearer <JWT>" \
   -d '{"task":"Yeni görev"}'
- Başarılı (201): `{ "id": 5, "task":"Yeni görev", "isCompleted":false, "uid": <userId> }`

6) PUT /api/todos/:id
- Açıklama: Mevcut todo güncelle (korumalı)
- Body: `{ "task": "Güncel görev", "isCompleted": true }`
- Örnek curl:
  curl -X PUT http://localhost:3000/api/todos/5 \
   -H "Content-Type: application/json" \
   -H "Authorization: Bearer <JWT>" \
   -d '{"task":"Güncel görev","isCompleted":true}'
- Başarılı (200): `{ "message":"Todo başarıyla güncellendi.","id":5 }`

7) DELETE /api/todos/:id
- Açıklama: Todo sil (korumalı)
- Örnek curl:
  curl -X DELETE http://localhost:3000/api/todos/5 \
   -H "Authorization: Bearer <JWT>"
- Başarılı (200): `{ "message":"Todo başarıyla silindi.","id":5 }`

Notlar
- Kayıt/giriş sonrası dönen token ile korumalı rotalara erişim sağlanır.
- Hata durumlarında endpointler 400/401/404 uygun statü kodları döner.