# KIPLPunch Attendance

Professional mobile attendance system with Flutter, Node.js, Express, JWT, and MySQL.

## Folder Structure

```text
kiplpunch/
  server.js
  db.sql
  .env
  package.json
  scripts/import-db.js
  src/
    middleware/
    models/
    routes/
    utils/
  mobile_app/
    pubspec.yaml
    lib/
      main.dart
      models/
      screens/
      services/
      utils/
      widgets/
  docs/
    API.md
    DEPLOYMENT.md
  Dockerfile
  docker-compose.yml
  nginx/kiplpunch.conf
```

## Local Setup

1. Install backend dependencies:

```bash
npm install
```

2. Configure `.env`:

```env
PORT=5000
DB_HOST=localhost
DB_USER=root
DB_PASSWORD=root
DB_NAME=attendance_db
JWT_SECRET=change_this_secret
JWT_EXPIRES_IN=1d
```

3. Create schema and sample data:

```bash
npm run db:seed
```

4. Start API:

```bash
npm run dev
```

5. Flutter app:

```bash
cd mobile_app
flutter pub get
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:5000/api
```

For a physical Android device, replace `10.0.2.2` with your machine LAN IP.

## Sample Users

Employee:

```text
email: aarav@company.com
password: employee123
```

Admin:

```text
username: admin
password: admin123
```

## Features

- Employee and admin JWT authentication
- Employee punch in, punch out, status, history, and total hours
- Optional GPS location field and selfie URL support
- Admin dashboard, attendance search, daily/weekly/monthly reports
- CSV and PDF export endpoints
- Logging and centralized error handling
- Flutter responsive UI with light/dark theme support
- Docker, Nginx, PM2, and AWS EC2 deployment notes
