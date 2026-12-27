const mqtt = require('mqtt');
const pool = require('../config/db');
const { parseTelemetry } = require('./parsers');

let client = null;
let lastErrorLoggedAt = 0;

function computeStatus(speedKmh, speedLimitKmh, ignitionOn) {
  if (!ignitionOn) return 'stopped';
  if (speedKmh <= 2) return 'idle';
  if (speedKmh > speedLimitKmh) return 'overspeed';
  return 'running';
}

function startMqtt(io) {
  const brokerUrl = process.env.MQTT_BROKER_URL || 'mqtt://127.0.0.1:1883';
  const topic = process.env.MQTT_TELEMETRY_TOPIC || 'gps/+/telemetry';

  client = mqtt.connect(brokerUrl, {
    username: process.env.MQTT_USERNAME || undefined,
    password: process.env.MQTT_PASSWORD || undefined,
    reconnectPeriod: 10000,
  });

  client.on('connect', () => {
    lastErrorLoggedAt = 0;
    console.log(`[MQTT] Connected to ${brokerUrl}, subscribing to ${topic}`);
    client.subscribe(topic);
  });

  client.on('error', (err) => {
    const now = Date.now();
    if (now - lastErrorLoggedAt > 60000) {
      lastErrorLoggedAt = now;
      console.warn(
        `[MQTT] Broker unavailable at ${brokerUrl} (${err.message}). Retrying quietly...`
      );
    }
  });

  client.on('message', async (msgTopic, payload) => {
    try {
      const point = parseTelemetry(msgTopic, payload);
      if (!point.imei || Number.isNaN(point.latitude) || Number.isNaN(point.longitude)) {
        return;
      }

      const [rows] = await pool.query(
        'SELECT * FROM vehicles WHERE imei = ? LIMIT 1',
        [point.imei]
      );
      if (!rows.length) {
        console.warn(`[MQTT] Unknown IMEI ${point.imei}`);
        return;
      }
      const vehicle = rows[0];
      const status = computeStatus(point.speedKmh, Number(vehicle.speed_limit_kmh), point.ignition);

      await pool.query(
        `INSERT INTO gps_positions (vehicle_id, latitude, longitude, heading, speed_kmh, ignition, satellites, recorded_at, raw_payload)
         VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)`,
        [
          vehicle.id,
          point.latitude,
          point.longitude,
          point.heading,
          point.speedKmh,
          point.ignition ? 1 : 0,
          point.satellites,
          point.recordedAt,
          JSON.stringify(point.raw || {}),
        ]
      );

      await pool.query(
        `INSERT INTO latest_positions
           (vehicle_id, latitude, longitude, heading, speed_kmh, battery_percent, gsm_signal, satellites, ignition_on, ac_on, status, address, last_updated)
         VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
         ON DUPLICATE KEY UPDATE
           latitude = VALUES(latitude),
           longitude = VALUES(longitude),
           heading = VALUES(heading),
           speed_kmh = VALUES(speed_kmh),
           battery_percent = VALUES(battery_percent),
           gsm_signal = VALUES(gsm_signal),
           satellites = VALUES(satellites),
           ignition_on = VALUES(ignition_on),
           ac_on = VALUES(ac_on),
           status = VALUES(status),
           address = COALESCE(VALUES(address), address),
           last_updated = VALUES(last_updated)`,
        [
          vehicle.id,
          point.latitude,
          point.longitude,
          point.heading,
          point.speedKmh,
          point.batteryPercent,
          point.gsmSignal,
          point.satellites,
          point.ignition ? 1 : 0,
          point.acOn ? 1 : 0,
          status,
          point.address,
          point.recordedAt,
        ]
      );

      if (status === 'overspeed') {
        const message = `Exceeded ${vehicle.speed_limit_kmh} km/h (recorded ${Math.round(point.speedKmh)} km/h)`;
        const [alertRes] = await pool.query(
          `INSERT INTO alerts (vehicle_id, alert_type, message) VALUES (?, 'overspeed', ?)`,
          [vehicle.id, message]
        );
        io.emit('vehicle:alert', {
          id: alertRes.insertId,
          vehicle_id: vehicle.id,
          plate_number: vehicle.plate_number,
          alert_type: 'overspeed',
          message,
          created_at: new Date().toISOString(),
        });
      }

      io.emit('vehicle:update', {
        id: vehicle.id,
        plate_number: vehicle.plate_number,
        model_name: vehicle.model_name,
        vehicle_type: vehicle.vehicle_type,
        imei: vehicle.imei,
        protocol: vehicle.protocol,
        speed_limit_kmh: Number(vehicle.speed_limit_kmh),
        mileage_kmpl: Number(vehicle.mileage_kmpl),
        driver_name: vehicle.driver_name,
        driver_phone: vehicle.driver_phone,
        engine_locked: Boolean(vehicle.engine_locked),
        latitude: point.latitude,
        longitude: point.longitude,
        heading: point.heading,
        speed_kmh: point.speedKmh,
        battery_percent: point.batteryPercent,
        gsm_signal: point.gsmSignal,
        satellites: point.satellites,
        ignition_on: point.ignition,
        ac_on: point.acOn,
        status,
        address: point.address,
        last_updated: point.recordedAt.toISOString(),
      });
    } catch (err) {
      console.error('[MQTT] Failed to handle packet:', err.message);
    }
  });
}

function publishCommand(imei, command) {
  if (!client || !client.connected) {
    return false;
  }
  const cmdTopic = `gps/${imei}/command`;
  client.publish(cmdTopic, JSON.stringify({ command, ts: Date.now() }));
  return true;
}

module.exports = { startMqtt, publishCommand };
