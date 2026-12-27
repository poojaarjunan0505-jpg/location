const express = require('express');
const pool = require('../config/db');
const auth = require('../middleware/auth');
const { publishCommand } = require('../mqtt/mqttClient');

const router = express.Router();

const VEHICLE_SELECT = `
  SELECT v.*, lp.latitude, lp.longitude, lp.heading, lp.speed_kmh, lp.today_km,
         lp.fuel_used_liters, lp.battery_percent, lp.gsm_signal, lp.satellites,
         lp.ignition_on, lp.ac_on, lp.status, lp.address, lp.status_since, lp.last_updated
  FROM vehicles v
  LEFT JOIN latest_positions lp ON lp.vehicle_id = v.id
`;

router.get('/', auth, async (req, res) => {
  try {
    const [rows] = await pool.query(
      `${VEHICLE_SELECT}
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
      latitude = 13.0827,
      longitude = 80.2707,
    } = req.body;

    if (!plate_number || !model_name || !imei) {
      return res.status(400).json({
        message: 'plate_number, model_name, and imei are required',
      });
    }

    const plate = String(plate_number).trim().toUpperCase();
    const cleanImei = String(imei).trim();

    const [result] = await pool.query(
      `INSERT INTO vehicles
        (owner_id, plate_number, model_name, vehicle_type, imei, protocol, speed_limit_kmh, mileage_kmpl, driver_name, driver_phone)
       VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
      [
        req.user.id,
        plate,
        String(model_name).trim(),
        vehicle_type,
        cleanImei,
        protocol,
        Number(speed_limit_kmh) || 80,
        Number(mileage_kmpl) || 10,
        driver_name || null,
        driver_phone || null,
      ]
    );

    const vehicleId = result.insertId;
    await pool.query(
      `INSERT INTO latest_positions
        (vehicle_id, latitude, longitude, heading, speed_kmh, today_km, fuel_used_liters, battery_percent, gsm_signal, satellites, ignition_on, ac_on, status, address)
       VALUES (?, ?, ?, 0, 0, 0, 0, 100, 4, 0, 0, 0, 'stopped', ?)`,
      [vehicleId, Number(latitude), Number(longitude), `Awaiting first GPS packet from IMEI ${cleanImei}`]
    );

    const [rows] = await pool.query(`${VEHICLE_SELECT} WHERE v.id = ? LIMIT 1`, [vehicleId]);
    const vehicle = rows[0];
    req.app.get('io')?.emit('vehicle:update', vehicle);
    return res.status(201).json({ vehicle });
  } catch (err) {
    if (err.code === 'ER_DUP_ENTRY') {
      return res.status(409).json({ message: 'Plate number or IMEI already exists' });
    }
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
      const locking = command === 'lock';
      await pool.query('UPDATE vehicles SET engine_locked = ? WHERE id = ?', [
        locking ? 1 : 0,
        vehicle.id,
      ]);
      if (locking) {
        await pool.query(
          `UPDATE latest_positions SET speed_kmh = 0, ignition_on = 0, status = 'stopped', last_updated = NOW() WHERE vehicle_id = ?`,
          [vehicle.id]
        );
      }
      const alertType = locking ? 'engine_lock' : 'engine_unlock';
      const alertMsg = locking
        ? `Engine lock command ${sent ? 'sent via MQTT' : 'queued (waiting for MQTT broker)'}.`
        : `Engine unlock command ${sent ? 'sent via MQTT' : 'queued (waiting for MQTT broker)'}.`;
      const [alertRes] = await pool.query(
        'INSERT INTO alerts (vehicle_id, alert_type, message) VALUES (?, ?, ?)',
        [vehicle.id, alertType, alertMsg]
      );
      req.app.get('io')?.emit('vehicle:alert', {
        id: alertRes.insertId,
        vehicle_id: vehicle.id,
        plate_number: vehicle.plate_number,
        alert_type: alertType,
        message: alertMsg,
        created_at: new Date().toISOString(),
      });
    }

    const [updatedRows] = await pool.query(`${VEHICLE_SELECT} WHERE v.id = ? LIMIT 1`, [vehicle.id]);
    const updatedVehicle = updatedRows[0];
    req.app.get('io')?.emit('vehicle:update', updatedVehicle);

    return res.json({
      ok: true,
      command,
      status: sent ? 'sent' : 'queued',
      vehicle: updatedVehicle,
    });
  } catch (err) {
    return res.status(500).json({ message: err.message });
  }
});

module.exports = router;
