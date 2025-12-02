# Flutter Todo (client)

Small Flutter client for the Todo REST API located in the `api/` folder of this workspace.

Features
- Login / Register (uses the API's /api/auth endpoints)
- See your todos, add, update (toggle completed) and delete (classic CRUD)

Run instructions
1. Make sure the API server (the `api/` folder) is running. By default the backend expects to run on port 3000 (`http://localhost:3000`).
2. From this folder run:

```bash
flutter pub get
flutter run
```

 - In-app settings
 - Open the app and tap the settings icon in the top-right to change the API host. The settings now has two fields: **IP** (e.g. 127.0.0.1 or 10.0.2.2) and **Port** (e.g. 3000). Tap save and use "Test bağlantı" to verify connectivity.
 - Open the app and tap the settings icon in the top-right to change the API host. The settings now has two fields: **IP** (e.g. 127.0.0.1 or 10.0.2.2) and **Port** (e.g. 3000). Tap save and use "Test bağlantı" to verify connectivity.

Auto-login
- When you successfully register or login, the returned JWT token is saved in the device's local storage (SharedPreferences) so you stay logged in.
- On app start the client checks for a saved token and navigates directly to the Todos screen if a valid token is present.

Important: emulator networking
- If you run on Android emulator use `http://10.0.2.2:3000` as the backend host — update `lib/services/api_service.dart` -> `baseUrl` accordingly.
- On iOS simulator `http://localhost:3000` usually works. On real devices use your machine's LAN IP address (e.g. `http://192.168.1.5:3000`).

Backend docs
- The API examples and expected endpoints are in `api/readme.md` in this workspace. Make sure you can register/login and obtain a JWT token; the app stores the token in shared preferences and uses it on protected endpoints.

If you want improvements or a different state management approach, I can extend this app with better error handling, more robust auth flows, and tests.
