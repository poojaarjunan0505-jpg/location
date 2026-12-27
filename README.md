# GPS Track — Vehicle Tracking Platform

Complete workspace organized cleanly into three independent folders so everything is easy to find and run.

## Project Structure

```text
location/
├── frontend/          # Website (React + Vite + Leaflet Satellite + Capacitor ready)
│   ├── public/        # App icon & PWA manifest
│   ├── src/
│   │   ├── components/   # SidebarDrawer, StatusSummaryBar, VehicleCard, VehicleSvg, QuickActionSheet
│   │   ├── config/       # API URL & Google Maps external launcher helpers
│   │   ├── pages/        # Login, LiveMap, HistoryPlayback, Analytics, Geofence, Reports, Tickets, Settings
│   │   ├── services/     # Demo fleet simulator, REST API & Socket.IO client
│   │   ├── App.jsx
│   │   ├── main.jsx
│   │   └── styles.css
│   ├── capacitor.config.json
│   ├── package.json
│   └── README.md
│
├── backend/           # Server API (Node.js + Express + MySQL + MQTT + Socket.IO)
│   ├── mosquitto/     # Eclipse Mosquitto MQTT broker config
│   ├── scripts/       # MQTT GPS simulator (simulate_mqtt.js)
│   ├── sql/           # MySQL database schema & sample vehicles (schema.sql)
│   ├── src/
│   │   ├── config/       # MySQL connection pool
│   │   ├── middleware/   # JWT authentication
│   │   ├── mqtt/         # MQTT client & GT06 / Teltonika / Coban / JSON parsers
│   │   ├── routes/       # auth, vehicles, geofences, alerts, fuel, tickets, reports
│   │   └── server.js
│   ├── docker-compose.yml
│   ├── .env.example
│   ├── package.json
│   └── README.md
│
├── mobile-app/        # Flutter Mobile App (Android & iOS)
│   ├── lib/
│   │   ├── core/         # Config & theme
│   │   ├── models/       # Vehicle, GpsPoint, Geofence, Alert, Ticket models
│   │   ├── screens/      # Login, Dashboard, LiveMap, HistoryPlayback, Analytics, Features
│   │   ├── services/     # API, Socket.IO, Demo simulator, Google Maps launcher
│   │   └── widgets/      # Drawer, StatusSummaryBar, VehicleCard, VehicleIllustration, QuickActionSheet
│   ├── android/
│   ├── ios/
│   ├── test/
│   └── pubspec.yaml
│
├── .gitignore
└── README.md
```

---

## Quick Start Commands (PowerShell)

> Use **`npm.cmd`** on Windows if PowerShell blocks `npm.ps1`.

### 1. Run Frontend Website
```powershell
cd C:\Users\Dell\Documents\gps\location\frontend
npm.cmd run dev
```
Open **`http://localhost:5173`** — login with **`admin` / `admin123`**.

### 2. Run Backend API
```powershell
cd C:\Users\Dell\Documents\gps\location\backend
npm.cmd run dev
```
Health check: **`http://localhost:5000/api/health`**.  
*(See [backend/README.md](backend/README.md) for MySQL & Eclipse Mosquitto setup.)*

### 3. Simulate Live GPS Trackers (optional)
```powershell
cd C:\Users\Dell\Documents\gps\location\backend
npm.cmd run simulate:mqtt
```

### 4. Run Flutter Mobile App (optional)
```powershell
cd C:\Users\Dell\Documents\gps\location\mobile-app
flutter run
```

### 5. Convert Finished Website to Android / iOS App (Capacitor)
See [frontend/README.md](frontend/README.md) for step-by-step Capacitor commands.
