const express = require('express');
const pool = require('../config/db');
const auth = require('../middleware/auth');
const { publishCommand } = require('../mqtt/mqttClient');

const router = express.Router();

router.get('/', auth, async (req, res) => {
  try {
    const [rows] = await pool.query(
      `SELECT v.*, lp.latitude, lp.longitude, lp.heading, lp.speed_kmh, lp.today_km,
              lp.fuel_used_liters, lp.battery_percent, lp.gsm_signal, lp.satellites,
              lp.ignition_on, lp.ac_on, lp.status, lp.address, lp.status_since, lp.last_updated
       FROM vehicles v
       LEFT JOIN latest_positions lp ON lp.vehicle_id = v.id
       WHERE v.owner_id = ? OR ? = 'admin'
       ORDER BY v.id DESC`,
      [req.user.id, req.user.role]
    );
    return res.json({ vehicles: rows });
  } catch (err) {
    return res.status(500).json({ message: err.message });
  }
});

router.post('/', auth, async (req, res) => {
  try {
    const {
      plate_number,
      model_name,
      vehicle_type = 'car',
      imei,
      protocol = 'gt06',
      speed_limit_kmh = 80,
      mileage_kmpl = 10,
      driver_name,
      driver_phone,
    } = req.body;

    if (!plate_number || !model_name || !imei) {
      return res.status(400).json({ message: 'plate_number, model_name, and imei are required' });
    }

    const [result] = await pool.query(
      `INSERT INTO vehicles
        (owner_id, plate_number, model_name, vehicle_type, imei, protocol, speed_limit_kmh, mileage_kmpl, driver_name, driver_phone)
       VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
      [
        req.user.id,
        plate_number.toUpperCase(),
        model_name,
        vehicle_type,
        imei,
        protocol,
        speed_limit_kmh,
        mileage_kmpl,
        driver_name || null,
        driver_phone || null,
      ]
    );
    return res.status(201).json({ id: result.insertId, plate_number });
  } catch (err) {
    return res.status(500).json({ message: err.message });
  }
});

router.get('/:id/history', auth, async (req, res) => {
  try {
    const { from, to } = req.query;
    let sql = `SELECT latitude, longitude, heading, speed_kmh, ignition, satellites, recorded_at
               FROM gps_positions WHERE vehicle_id = ?`;
    const params = [req.params.id];
    if (from) {
      sql += ' AND recorded_at >= ?';
      params.push(from);
    }
    if (to) {
      sql += ' AND recorded_at <= ?';
      params.push(to);
    }
    sql += ' ORDER BY recorded_at ASC LIMIT 2000';
    const [rows] = await pool.query(sql, params);
    return res.json({ points: rows });
  } catch (err) {
    return res.status(500).json({ message: err.message });
  }
});

router.post('/:id/command', auth, async (req, res) => {
  try {
    const { command } = req.body;
    if (!['lock', 'unlock', 'reboot', 'status'].includes(command)) {
      return res.status(400).json({ message: 'Invalid command' });
    }
    const [rows] = await pool.query('SELECT * FROM vehicles WHERE id = ? LIMIT 1', [req.params.id]);
    if (!rows.length) return res.status(404).json({ message: 'Vehicle not found' });
    const vehicle = rows[0];

    const sent = publishCommand(vehicle.imei, command);
    await pool.query(
      'INSERT INTO device_commands (vehicle_id, command, status) VALUES (?, ?, ?)',
      [vehicle.id, command, sent ? 'sent' : 'queued']
    );
    if (command === 'lock' || command === 'unlock') {
      await pool.query('UPDATE vehicles SET engine_locked = ? WHERE id = ?', [
        command === 'lock' ? 1 : 0,
        vehicle.id,
      ]);
    }
    return res.json({ ok: true, command, status: sent ? 'sent' : 'queued' });
  } catch (err) {
    return res.status(500).json({ message: err.message });
  }
});

module.exports = router;
