const express = require('express');
const pool = require('../config/db');
const auth = require('../middleware/auth');

const router = express.Router();

router.get('/fuel-prices', auth, async (_req, res) => {
  const [rows] = await pool.query('SELECT * FROM fuel_prices WHERE id = 1');
  res.json(rows[0] || { diesel_price: 92.4, petrol_price: 100.75 });
});

router.put('/fuel-prices', auth, async (req, res) => {
  const { diesel_price, petrol_price } = req.body;
  await pool.query(
    `INSERT INTO fuel_prices (id, diesel_price, petrol_price) VALUES (1, ?, ?)
     ON DUPLICATE KEY UPDATE diesel_price = VALUES(diesel_price), petrol_price = VALUES(petrol_price)`,
    [diesel_price, petrol_price]
  );
  res.json({ ok: true });
});

router.get('/tickets', auth, async (_req, res) => {
  const [rows] = await pool.query('SELECT * FROM support_tickets ORDER BY id DESC');
  res.json({ tickets: rows });
});

router.post('/tickets', auth, async (req, res) => {
  const { subject, vehicle_plate, message } = req.body;
  const [result] = await pool.query(
    'INSERT INTO support_tickets (user_id, vehicle_plate, subject, message) VALUES (?, ?, ?, ?)',
    [req.user.id, vehicle_plate || null, subject, message]
  );
  res.status(201).json({ id: result.insertId });
});

router.get('/reports/summary', auth, async (_req, res) => {
  const [rows] = await pool.query(
    `SELECT v.id, v.plate_number, v.vehicle_type, lp.today_km, lp.fuel_used_liters, lp.speed_kmh, lp.status, lp.last_updated
     FROM vehicles v
     LEFT JOIN latest_positions lp ON lp.vehicle_id = v.id
     ORDER BY v.id`
  );
  res.json({ summary: rows });
});

module.exports = router;
