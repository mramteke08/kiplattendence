# API Documentation

Base URL: `http://localhost:5000/api`

Protected endpoints require:

```http
Authorization: Bearer <jwt>
```

## Authentication

### Employee Login

`POST /auth/login`

```json
{
  "email": "aarav@company.com",
  "password": "employee123"
}
```

### Admin Login

`POST /auth/admin/login`

```json
{
  "username": "admin",
  "password": "admin123"
}
```

### Current User

`GET /auth/me`

## Employee Attendance

### Punch In

`POST /attendance/punch-in`

```json
{
  "location": "28.6139,77.2090",
  "selfie_url": "https://storage.example.com/selfies/123.jpg"
}
```

### Punch Out

`POST /attendance/punch-out`

```json
{
  "location": "28.6139,77.2090",
  "selfie_url": "https://storage.example.com/selfies/124.jpg"
}
```

### Today Status

`GET /attendance/status`

### Employee History

`GET /attendance/history?limit=30&offset=0`

### Monthly Total Hours

`GET /attendance/total-hours`

## Admin

### Dashboard Summary

`GET /admin/dashboard`

### Employees

`GET /admin/employees`

### All Attendance

`GET /admin/attendance?page=1&limit=20&search=aarav&start_date=2026-05-01&end_date=2026-05-31`

### Daily Report

`GET /admin/report/daily?date=2026-05-20`

### Weekly Report

`GET /admin/report/weekly?start_date=2026-05-18&end_date=2026-05-24`

### Monthly Report

`GET /admin/report/monthly?month=5&year=2026`

### Search Attendance

`GET /admin/search?search=aarav`

### Export CSV

`GET /admin/export/csv?start_date=2026-05-01&end_date=2026-05-31`

### Export PDF

`GET /admin/export/pdf?start_date=2026-05-01&end_date=2026-05-31`
