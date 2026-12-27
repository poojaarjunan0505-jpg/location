require('dotenv').config();
const http = require('http');
const express = require('express');
const cors = require('cors');
const { Server } = require('socket.io');

const pool = require('./config/db');
const authRoutes = require('./routes/auth');
const vehicleRoutes = require('./routes/vehicles');
const geofenceRoutes = require('./routes/geofences');
const alertRoutes = require('./routes/alerts');
const miscRoutes = require('./routes/misc');
const { startMqtt } = require('./mqtt/mqttClient');

const app = express();
app.use(cors({ origin: process.env.CORS_ORIGIN || '*' }));
app.use(express.json());

const server = http.createServer(app);
const io = new Server(server, {
  cors: { origin: process.env.CORS_ORIGIN || '*' },
});
app.set('io', io);

app.get('/api/health', async (_req, res) => {
  let dbStatus = 'disconnected';
  try {
    await pool.query('SELECT 1');
    dbStatus = 'connected';
  } catch (err) {
    dbStatus = err.code || err.message;
  }
  res.json({
    status: 'ok',
    service: 'gps-track-backend',
    database: dbStatus,
    time: new Date().toISOString(),
  });
});

app.use('/api/auth', authRoutes);
app.use('/api/vehicles', vehicleRoutes);
app.use('/api/geofences', geofenceRoutes);
app.use('/api/alerts', alertRoutes);
app.use('/api', miscRoutes);

io.on('connection', (socket) => {
  console.log(`[Socket.IO] Client connected: ${socket.id}`);
  socket.on('disconnect', () => {
    console.log(`[Socket.IO] Client disconnected: ${socket.id}`);
  });
});

async function checkDatabase() {
  try {
    await pool.query('SELECT 1');
    console.log(`[DB] Connected to MySQL database "${process.env.DB_NAME || 'gps_track'}"`);
  } catch (err) {
    console.error(
      `[DB] MySQL connection failed (${err.code || err.message}). Check DB_PASSWORD and import backend/sql/schema.sql.`
    );
  }
}

startMqtt(io);

const port = Number(process.env.PORT || 5000);
server.listen(port, async () => {
  console.log(`[API] GPS Track backend running at http://localhost:${port}`);
  await checkDatabase();
});
