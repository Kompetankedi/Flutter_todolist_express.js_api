# TodoListWithAPI — Project README

This repository contains two parts:

- api/ — An Express.js REST API that provides authentication (register/login) and a protected Todo CRUD (create, read, update, delete) set of endpoints.
- flutter_todo/ — A Flutter client app (mobile) that consumes the API: register/login, persists JWT token, shows todos, and performs CRUD operations.

Below you'll find a short explanation of how each part works, how to run them locally, and useful debugging tips.

---

## Backend (api/)

Overview
- Built with Express.js, it exposes endpoints for auth and todos. Authentication is JWT-based; protected routes require `Authorization: Bearer <JWT>` header.
- DB access uses `dbConfig.js` and `todoService.js` + `authService.js` for business logic.

Important files
- `server.js` — main Express entrypoint and route definitions
- `authService.js` — register/login logic and token creation
- `todoService.js` — CRUD operations against the database
- `dbConfig.js` — database connection configuration
- `middleware/auth.js` — JWT authentication middleware
- `.env` — environment variables (JWT secret, DB connection, PORT)

Routes (summary)
- GET / — health check (responds: "Todo Listesi API çalışıyor!")
- POST /api/auth/register — body: { username, password } → 201 + token/userId
- POST /api/auth/login — body: { username, password } → 200 + token/userId
- GET /api/todos — protected, returns array of todos for the authenticated user
- POST /api/todos — protected, body { task } → create todo for user
- PUT /api/todos/:id — protected, body { task, isCompleted } → update
- DELETE /api/todos/:id — protected → delete

Notes & important details
- All protected routes check JWT middleware (auth.js) and use req.userId.
- update (PUT) requires both `task` and `isCompleted` in the payload — server validates and returns 400 if missing.
- delete route fixed: earlier there was a typo calling `todoServicse.deleteTodo` which has been corrected to `todoService.deleteTodo` (see server.js). If you encounter consistent 500s, check server logs for errors.

Run locally
1. Install dependencies and start the server inside `/api`:

```bash
cd api
npm install
# run (use nodemon for dev if you like)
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
