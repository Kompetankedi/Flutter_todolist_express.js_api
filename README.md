# TodoListWithAPI — Proje README

Bu depo iki kısımdan oluşmaktadır:

- **api/** — Kimlik doğrulama (kayıt/giriş) ve korumalı bir Yapılacaklar CRUD (oluşturma, okuma, güncelleme, silme) uç nokta kümesi sağlayan bir **Express.js REST API**.
- **flutter_todo/** — API'yi kullanan bir **Flutter istemci uygulaması (mobil)**: kayıt/giriş yapar, JWT jetonunu kalıcı hale getirir, yapılacakları gösterir ve CRUD işlemlerini gerçekleştirir.

Aşağıda, her bir parçanın nasıl çalıştığına dair kısa bir açıklama, bunların yerel olarak nasıl çalıştırılacağı ve faydalı hata ayıklama ipuçları bulacaksınız.

---

## 🚀 Backend (api/)

### Genel Bakış

* **Express.js** ile inşa edilmiştir, kimlik doğrulama (auth) ve yapılacaklar (todos) için uç noktalar sunar. Kimlik doğrulama **JWT tabanlıdır**; korumalı rotalar `Authorization: Bearer <JWT>` başlığını gerektirir.
* VT (Veritabanı) erişimi için **`dbConfig.js`** kullanılırken, iş mantığı için **`todoService.js`** ve **`authService.js`** kullanılır.

### Önemli Dosyalar

* **`server.js`** — Ana Express giriş noktası ve rota tanımları
* **`authService.js`** — Kayıt/giriş mantığı ve jeton oluşturma
* **`todoService.js`** — Veritabanına karşı CRUD işlemleri
* **`dbConfig.js`** — Veritabanı bağlantı yapılandırması
* **`middleware/auth.js`** — JWT kimlik doğrulama ara yazılımı
* **`.env`** — Ortam değişkenleri (JWT sırrı, VT bağlantısı, PORT)

### Rotalar (Özet)

* `GET /` — Durum kontrolü (yanıt: "Todo Listesi API çalışıyor!")
* `POST /api/auth/register` — body: `{ username, password }` → 201 + token/userId
* `POST /api/auth/login` — body: `{ username, password }` → 200 + token/userId
* `GET /api/todos` — korumalı, kimliği doğrulanmış kullanıcı için yapılacaklar dizisini döndürür
* `POST /api/todos` — korumalı, body `{ task }` → kullanıcı için yapılacak oluşturur
* `PUT /api/todos/:id` — korumalı, body `{ task, isCompleted }` → güncelleme
* `DELETE /api/todos/:id` — korumalı → silme

### Notlar ve Önemli Detaylar

* Tüm **korumalı rotalar** JWT ara yazılımını (`auth.js`) kontrol eder ve `req.userId`'ı kullanır.
* Güncelleme (`PUT`) işlemi, payload'da hem **`task`** hem de **`isCompleted`** gerektirir. Eksik olması durumunda sunucu doğrulama yapar ve **400** döndürür.
* Silme rotası düzeltildi: Daha önce `todoServicse.deleteTodo` şeklinde bir yazım hatası vardı, bu **`todoService.deleteTodo`** olarak düzeltildi (`server.js`'e bakın). Sürekli 500 hatalarıyla karşılaşırsanız, sunucu günlüklerini kontrol edin.

### Yerel Çalıştırma

1. Bağımlılıkları yükleyin ve sunucuyu `/api` içinde başlatın:

```bash
cd api
npm install
# çalıştır (geliştirme için isterseniz nodemon kullanın)
node server.js
```

2. Make sure `.env` is configured (JWT secret, DB connection). Default server port is 3000.

Test the server root
```bash
curl http://localhost:3000/
# expected: Todo Listesi API çalışıyor!
```

Debugging tips
- If the Flutter app reports network errors, ensure the server is reachable from emulator/device.
- For Android emulator use `http://10.0.2.2:3000` (or `10.0.3.2` for Genymotion). For iOS simulator `http://localhost:3000` / `http://127.0.0.1:3000` usually works. For physical devices use your host machine IP (e.g. `http://192.168.x.y:3000`).

---

## Flutter client (flutter_todo/)

Overview
- A simple Flutter client for the Todo API. Implements register, login, token persistence, and a todo list with add/toggle/delete.
- Uses `http`, `provider`, and `shared_preferences` packages.

Key implementation details
- `lib/services/api_service.dart` — REST client. Stores API IP & port in SharedPreferences separately and builds base URL dynamically.
- `lib/providers/auth_provider.dart` — loads saved JWT on construction and exposes `isLoggedIn` + `initialized` flags.
- `lib/screens/login_screen.dart`, `register_screen.dart`, `todos_screen.dart` — UI screens for auth and todo CRUD.
- `lib/screens/settings_screen.dart` — settings screen where you can set the backend IP and port and test connectivity (ping `/`).
- `lib/widgets/main_app_bar.dart` — app bar showing connection status and a settings button.

Token persistence & auto-login
- When you login or register the returned JWT is stored in SharedPreferences and loaded at app startup.
- The login screen listens for the provider initialization and navigates directly to the Todos screen when a valid saved token is present.

Running the Flutter app
1. From project root run:

```bash
cd flutter_todo
flutter pub get
flutter run
```

2. If you see connectivity errors in the client: open Settings (top-right gear) and set IP + Port. For Android emulator use `10.0.2.2` as IP and port `3000`, for iOS simulator `127.0.0.1` (or `localhost`).

Notes / gotchas
- The server expects the `task` field together with `isCompleted` for PUT requests — the client sends both when toggling or updating todos.
- Delete errors (500) were previously due to a typo on the server; that has been fixed. If you still encounter server 500s while deleting, check the API logs at the server console.
- For production, consider using `flutter_secure_storage` for tokens instead of SharedPreferences.

---

If you'd like, I can:
- Add tests (unit + integration) for client and server
- Improve the UI/UX of the Flutter client (edit-todo UI, nicer error messages)
- Add SSL / HTTPS support or environment-specific base URLs

If you want any of the above, tell me which area to improve next and I'll implement it.
