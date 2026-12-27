# GPS Track — Mobile-First Web App (Capacitor Ready)

Built with **React + Vite + Leaflet (free Satellite / Hybrid / Street) + Socket.IO**.
Designed **mobile-first** so you can finish the website first and package the **exact same code** into Android & iOS apps using **Capacitor** (plus instant PWA install from Chrome).

## 1. Install Node.js (one-time)
Node.js is not currently installed on this PC. Download and install **Node.js LTS** from:
https://nodejs.org/

Then close and reopen VS Code / PowerShell and verify:
```powershell
node -v
npm -v
```

## 2. Run the Website Locally
```powershell
cd C:\Users\Dell\Documents\gps\location\frontend
npm install
npm run dev
```
Open the URL shown (usually `http://localhost:5173`).

- Runs immediately in **Demo Mode** with live-moving Bus, Lorry, Car, Van, and Bike fleet data.
- Default login: `admin` / `admin123`.
- Resize the browser window to phone width (`375px`) to preview the mobile app layout!

## 3. Connect to Your Node.js + MySQL + MQTT Backend
1. Copy `.env.example` to `.env`:
   ```powershell
   copy .env.example .env
   ```
2. Set `VITE_USE_MOCK=false`, `VITE_API_URL=http://localhost:5000/api`, `VITE_SOCKET_URL=http://localhost:5000` (or toggle it directly inside **Settings** in the app).

## 4. Convert This Finished Website into an Android / iOS App (Capacitor)
Once your website is ready:
```powershell
cd C:\Users\Dell\Documents\gps\location\frontend
npm install @capacitor/core @capacitor/cli @capacitor/android @capacitor/ios
npm run build
npx cap add android
npx cap sync
npx cap open android
```
Then press **Run** in Android Studio to generate your `.apk` / `.aab` for Google Play!

Every time you update the website later, just run:
```powershell
npm run cap:sync
```
