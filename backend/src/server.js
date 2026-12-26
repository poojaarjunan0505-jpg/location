require('dotenv').config();
const http = require('http');
const express = require('express');
const cors = require('cors');
const { Server } = require('socket.io');

const authRoutes = require('./routes/auth');
const vehicleRoutes = require('./routes/vehicles');
const geofenceRoutes = require('./routes/geofences');
const alertRoutes = require('./routes/alerts');
const miscRoutes = require('./routes/misc');
const { startMqtt } = require('./mqtt/mqttClient');

const app = express();
app.use(cors({ origin: process.env.CORS_ORIGIN || '*' }));
app.use(express.json());

app.get('/api/health', (_req, res) => {
  res.json({ status: 'ok', service: 'gps-track-backend', time: new Date().toISOString() });
});

app.use('/api/auth', authRoutes);
app.use('/api/vehicles', vehicleRoutes);
app.use('/api/geofences', geofenceRoutes);
app.use('/api/alerts', alertRoutes);
app.use('/api', miscRoutes);

const server = http.createServer(app);
const io = new Server(server, {
  cors: { origin: process.env.CORS_ORIGIN || '*' },
});

io.on('connection', (socket) => {
  console.log(`[Socket.IO] Client connected: ${socket.id}`);
  socket.on('disconnect', () => {
    console.log(`[Socket.IO] Client disconnected: ${socket.id}`);
  });
});

startMqtt(io);

const port = Number(process.env.PORT || 5000);
server.listen(port, () => {
  console.log(`[API] GPS Track backend running at http://localhost:${port}`);
});
