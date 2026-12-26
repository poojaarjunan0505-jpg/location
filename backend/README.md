# GPS Track Backend

Stack: **Node.js + Express.js + MySQL 8 + MQTT (Eclipse Mosquitto) + Socket.IO**

## 1. Quick Start (MySQL + Mosquitto)

If you have Docker installed:
```bash
cd backend
docker compose up -d
```
This automatically starts **MySQL 8** (importing `sql/schema.sql`) on port `3306` and **Eclipse Mosquitto MQTT** on port `1883`.

Without Docker, install MySQL 8 and Eclipse Mosquitto locally, then import:
```bash
mysql -u root -p < sql/schema.sql
```

## 2. Start Backend API + MQTT Listener + Socket.IO
```bash
cd backend
cp .env.example .env
# Edit .env with your DB password and a random JWT_SECRET
npm install
npm run dev
```

Health check: `http://localhost:5000/api/health`

> **Note:** Update the seeded `admin` password hash in production, or create a user with `POST /api/auth/register`.

## 3. Test Real-Time GPS Updates (Simulated MQTT)
In a second terminal:
```bash
cd backend
npm run simulate:mqtt
```
This publishes Bus, Lorry, and Van GPS packets to `gps/{imei}/telemetry` every 2 seconds -> MQTT -> MySQL -> Socket.IO `vehicle:update`.

## 4. Connect the Flutter App to the Live Backend
In the Flutter app:
- Open **Drawer → Settings** and turn off **Use Demo / Simulated GPS Mode**, OR set `ApiConfig.useMockMode = false` in `lib/core/config/api_config.dart`.
- Android Emulator reaches your PC's `localhost:5000` at **`http://10.0.2.2:5000/api`**.
- A physical phone on the same Wi-Fi uses your PC's LAN IP (e.g., `http://192.168.1.10:5000/api`).

## 5. Connecting Real GPS Hardware (GT06 / Concox / Teltonika / Coban)
Hardware trackers speak TCP/binary or ASCII protocols. Run a small TCP-to-MQTT gateway (or Traccar forwarding webhook) that publishes to `gps/{imei}/telemetry`, then plug the exact packet decoder into `backend/src/mqtt/parsers/index.js`.

## 6. Enabling Google Maps in Flutter
1. Get a **Google Maps SDK for Android / iOS** API key from Google Cloud Console.
2. Run `flutter pub add google_maps_flutter`.
3. Add your key to `android/app/src/main/AndroidManifest.xml`:
   ```xml
   <meta-data
       android:name="com.google.android.geo.API_KEY"
       android:value="YOUR_GOOGLE_MAPS_API_KEY" />
   ```
4. Replace the preview `InteractiveViewer` canvas inside `lib/screens/live_map_screen.dart` with `GoogleMap(...)` using the same live `_vehicles` stream.
